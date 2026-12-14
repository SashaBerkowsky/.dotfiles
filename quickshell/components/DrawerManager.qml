pragma Singleton
import Quickshell
import QtQuick

// Tracks the one drawer allowed to be open; opening another closes it.
Singleton {
  property string current: ""
}
