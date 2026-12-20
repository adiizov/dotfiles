pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Polkit

// The system's authentication agent: when an app asks for elevated rights
// (pkexec, a package manager, a settings panel), polkit asks us for the password.
//
// Only one agent can be registered per session, so another agent such as
// hyprpolkitagent has to be stopped for this one to take over.
//
// The password goes straight from the field to polkit through `submit`;
// nothing here stores it.
Singleton {
    id: root

    readonly property bool registered: agent.isRegistered
    // True from the moment a request arrives until it succeeds, fails for good or is cancelled.
    readonly property bool active: agent.isActive
    readonly property AuthFlow flow: agent.flow

    function submit(response: string) {
        flow?.submit(response);
    }

    function cancel() {
        flow?.cancelAuthenticationRequest();
    }

    PolkitAgent {
        id: agent
    }
}
