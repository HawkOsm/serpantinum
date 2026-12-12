import QtQuick
import Quickshell
import Quickshell.Io

// Read-only view of osm-digest's day file ($XDG_DATA_HOME/osm-digest/today.json, a symlink to
// days/<date>.json). The digest replaces both by rename, so the file watch can miss a change:
// a slow timer reloads as a fallback. A missing or invalid file is "no data", silently.
Item {
    id: root
    visible: false

    property bool active: true

    readonly property string path: {
        let d = Quickshell.env("XDG_DATA_HOME");
        if (!d) d = (Quickshell.env("HOME") || "") + "/.local/share";
        return d + "/osm-digest/today.json";
    }

    property bool valid: false
    property string date: ""
    property var jobs: []
    property var news: []
    property var certs: []
    property var reminders: []

    // Jobs first seen today ("new") that are still unread.
    readonly property int newCount: {
        let n = 0;
        for (let i = 0; i < jobs.length; i++) {
            if (jobs[i].status === "new" && !jobs[i].read) n++;
        }
        return n;
    }

    property string _lastText: "\u0000"

    function reload() {
        if (root.active) file.reload();
    }

    function _list(v) {
        return Array.isArray(v) ? v.filter(x => x && typeof x === "object") : [];
    }

    function _parse(txt) {
        if (txt === root._lastText) return;
        root._lastText = txt;
        let d = null;
        if (txt !== "") {
            try {
                d = JSON.parse(txt);
            } catch (e) {
                d = null;
            }
        }
        if (!d || typeof d !== "object" || Array.isArray(d)) {
            root.valid = false;
            root.date = "";
            root.jobs = [];
            root.news = [];
            root.certs = [];
            root.reminders = [];
            return;
        }
        root.date = typeof d.date === "string" ? d.date : "";
        root.jobs = root._list(d.jobs);
        root.news = root._list(d.news);
        root.certs = root._list(d.certs);
        root.reminders = root._list(d.reminders);
        root.valid = true;
    }

    FileView {
        id: file
        path: root.active ? root.path : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root._parse(text())
        onLoadFailed: root._parse("")
    }

    Timer {
        interval: 300000
        repeat: true
        running: root.active
        onTriggered: file.reload()
    }
}
