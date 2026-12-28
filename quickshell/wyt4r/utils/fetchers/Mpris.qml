pragma Singleton

import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: mpris
    readonly property MprisPlayer activePlayer: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null
}
