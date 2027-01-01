pragma Singleton

import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: mpris
    readonly property var ignoredBrowsers: ["firefox", "zen", "librewolf", "floorp", "waterfox", "chromium", "chrome", "brave", "vivaldi", "opera", "edge"]
    readonly property MprisPlayer activePlayer: {
        const players = Mpris.players.values.filter(player => {
            const info = `${player.dbusName ?? ""} ${player.identity ?? ""} ${player.desktopEntry ?? ""}`.toLowerCase();

            return !ignoredBrowsers.some(browser => info.includes(browser));
        });

        return players.find(player => player.isPlaying) ?? players[0] ?? null;
    }
}
