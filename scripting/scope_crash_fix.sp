#include <sourcemod>
#include <morecolors>

#define IsHandleValid(%1) (%1 != INVALID_HANDLE)

public Plugin myinfo = {
    name = "Scope Crash Fix Informer",
    author = "JustGo",
    description = "Inform players how to fix crashes related to scoping in certain situations.",
    version = "1.0",
    url = ""
};

Handle g_PlayerTimers[MAXPLAYERS + 1] = { INVALID_HANDLE, ... };
ConVar g_cvInformInterval;

public void OnPluginStart() {
    g_cvInformInterval = CreateConVar("scf_inform_interval", "20.0", "Interval in seconds to inform players about scope crash fix.", _, true, 5.0, true, 300.0);
}

public void OnMapStart() {
    for (int i = 1; i <= MaxClients; i++) {
        g_PlayerTimers[i] = INVALID_HANDLE;
    }
}

public void OnClientPostAdminCheck(int client) {
    QueryCvars(client);
}

public void OnClientDisconnect(int client) {
    if (IsHandleValid(g_PlayerTimers[client])) { 
        KillTimer(g_PlayerTimers[client]); 
        g_PlayerTimers[client] = INVALID_HANDLE; 
    }
}

stock void QueryCvars(int client) {
    QueryClientConVar(client, "hud_draw_active_reticle", QueryHudCvars);
    QueryClientConVar(client, "hud_draw_fixed_reticle", QueryHudCvars);
}

public void QueryHudCvars(QueryCookie cookie, int client, ConVarQueryResult result, const char[] cvarName, const char[] cvarValue) {
    if (result == ConVarQuery_Okay) {
        if (StrEqual(cvarValue, "1") && IsClientInGame(client)) {
            CPrintToChat(client, "{green}[Scope Crash Fix]{default} Open your console and type \"{lightgreen}%s 0{default}\" to prevent AWP scope crashes.", cvarName);
            PrintToConsole(client, "*************************************************************************************");
            PrintToConsole(client, "* Scope Crash Fix: To prevent crashes when scoping with AWP, set the following cvars:");
            PrintToConsole(client, "*   %s 0", cvarName);
            PrintToConsole(client, "*************************************************************************************");

            if (g_PlayerTimers[client] == INVALID_HANDLE) {
                g_PlayerTimers[client] = CreateTimer(g_cvInformInterval.FloatValue, TimerInform, client, TIMER_FLAG_NO_MAPCHANGE);
            }
        }
    }
}

public Action TimerInform(Handle timer, any client) {
    if (IsClientInGame(client)) {
        QueryCvars(client);
    }

    g_PlayerTimers[client] = INVALID_HANDLE;
    return Plugin_Stop;
}