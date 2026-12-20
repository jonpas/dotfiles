#!/usr/bin/env python3
"""Screensaver inhibit service for X11 window managers without a desktop session.

Provides org.freedesktop.ScreenSaver Inhibit/UnInhibit on the session bus (used by Firefox, Zoom,
Chromium, mpv...) and suspends the X screensaver (including DPMS and xss-lock) while any program
holds an inhibit. Inhibits are released when the program calls UnInhibit or disconnects from D-Bus.

Exits if another program already provides the service (eg. a desktop environment).
Requires: python-dbus, python-gobject, python-xcffib
"""

import sys

import dbus
import dbus.mainloop.glib
import dbus.service
import xcffib
import xcffib.screensaver
from gi.repository import GLib

NAME = "org.freedesktop.ScreenSaver"
PATHS = ("/org/freedesktop/ScreenSaver", "/ScreenSaver")  # Chromium/Zoom use the first, Firefox the second


class ScreenSaver(dbus.service.Object):
    def __init__(self, bus, path, inhibitor):
        super().__init__(bus, path)
        self.inhibitor = inhibitor

    @dbus.service.method(NAME, in_signature="ss", out_signature="u", sender_keyword="sender")
    def Inhibit(self, app, reason, sender):
        return self.inhibitor.add(sender, app, reason)

    @dbus.service.method(NAME, in_signature="u", sender_keyword="sender")
    def UnInhibit(self, cookie, sender):
        self.inhibitor.remove(cookie)

    @dbus.service.method(NAME, out_signature="b")
    def GetActive(self):
        return False


class Inhibitor:
    def __init__(self, bus):
        self.bus = bus
        self.cookies = {}  # cookie -> (sender, app, reason)
        self.next_cookie = 1
        self.suspended = False

        # Suspension lasts while this X connection is open (released automatically if we exit)
        self.x = xcffib.connect()
        self.saver = self.x(xcffib.screensaver.key)

        bus.add_signal_receiver(self.name_owner_changed, "NameOwnerChanged",
                                "org.freedesktop.DBus", "org.freedesktop.DBus", "/org/freedesktop/DBus")

    def add(self, sender, app, reason):
        cookie = self.next_cookie
        self.next_cookie += 1
        self.cookies[cookie] = (sender, app, reason)
        print(f"Inhibit {cookie}: {app} ({reason})", flush=True)
        self.update()
        return cookie

    def remove(self, cookie):
        if self.cookies.pop(cookie, None):
            print(f"UnInhibit {cookie}", flush=True)
            self.update()

    def name_owner_changed(self, name, old_owner, new_owner):
        # Drop inhibits of programs that left the bus without UnInhibit (eg. crashed)
        if new_owner == "" and name.startswith(":"):
            for cookie in [c for c, (sender, _, _) in self.cookies.items() if sender == name]:
                self.remove(cookie)

    def update(self):
        suspend = bool(self.cookies)
        if suspend != self.suspended:
            self.saver.Suspend(int(suspend))
            self.x.flush()
            self.suspended = suspend
            print("Screensaver", "suspended" if suspend else "resumed", flush=True)


def main():
    dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()

    reply = bus.request_name(NAME, dbus.bus.NAME_FLAG_DO_NOT_QUEUE)
    if reply != dbus.bus.REQUEST_NAME_REPLY_PRIMARY_OWNER:
        print(f"{NAME} is already provided, exiting", file=sys.stderr)
        return 1

    inhibitor = Inhibitor(bus)
    objects = [ScreenSaver(bus, path, inhibitor) for path in PATHS]  # noqa: F841 (keep exported)
    GLib.MainLoop().run()


if __name__ == "__main__":
    sys.exit(main())
