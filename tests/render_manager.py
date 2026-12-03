#!/usr/bin/env python3
"""Open waytouch-manager offscreen, render the window to a PNG, quit.

Usage: render_manager.py PATH/TO/waytouch-manager OUT.png [key=value ...]
(key = color-scheme | accent | gtk-theme | css). Needs a GDK display, e.g.
GDK_BACKEND=broadway with gtk4-broadwayd running. Exit 0 only if a PNG was made.
"""
import importlib.machinery
import importlib.util
import os
import sys

loader = importlib.machinery.SourceFileLoader("wm", sys.argv[1])
spec = importlib.util.spec_from_loader("wm", loader)
wm = importlib.util.module_from_spec(spec)
loader.exec_module(wm)

import gi  # noqa: E402
gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, GLib, Graphene, Gtk  # noqa: E402

out = sys.argv[2]
overrides = dict(a.split("=", 1) for a in sys.argv[3:])
present = Adw.ApplicationWindow.present


def hooked(self):
    present(self)

    def shot():
        w, h = self.get_width(), self.get_height()
        snap = Gtk.Snapshot()
        Gtk.WidgetPaintable.new(self).snapshot(snap, w, h)
        tex = self.get_renderer().render_texture(snap.to_node(),
                                                 Graphene.Rect().init(0, 0, w, h))
        tex.save_to_png(out)
        self.get_application().quit()
        return False
    GLib.timeout_add(2000, shot)


Adw.ApplicationWindow.present = hooked
GLib.timeout_add_seconds(30, lambda: sys.exit("timed out"))
sys.argv = [sys.argv[0]]
wm.run_gui(overrides)
sys.exit(0 if os.path.isfile(out) and os.path.getsize(out) > 0 else "no PNG written")
