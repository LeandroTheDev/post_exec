#include <sourcemod>

public Plugin myinfo =
{
    name        = "Post Exec",
    author      = "LeandroTheDev",
    description = "Post exec function",
    version     = "1.0",
    url         = "https://github.com/LeandroTheDev/post_exec"
};

char   gv_PostExecPath[PLATFORM_MAX_PATH];
float  gv_PostExecDelayToExec;
bool   gv_PostExecRunOnMapStart;

ConVar g_PostExecPath;
ConVar g_PostExecDelayToExec;
ConVar g_PostExecRunOnMapStart;

void   ReadVariables()
{
    g_PostExecPath.GetString(gv_PostExecPath, sizeof(gv_PostExecPath));
    PrintToServer("[PostExec] Post exec path: %s", gv_PostExecPath);

    gv_PostExecDelayToExec = g_PostExecDelayToExec.FloatValue;
    PrintToServer("[PostExec] Post exec delay to exec: %f", gv_PostExecDelayToExec);

    gv_PostExecRunOnMapStart = g_PostExecRunOnMapStart.BoolValue;
    PrintToServer("[PostExec] Post exec run on map start: %b", gv_PostExecRunOnMapStart);
}

void RunExec()
{
    if (gv_PostExecPath[0] == '\0')
    {
        PrintToServer("[PostExec] No postExec parameter found.");
        return;
    }

    if (gv_PostExecDelayToExec > 0.0)
        CreateTimer(gv_PostExecDelayToExec, Timer_ExecuteCfg);
    else
        ExecuteCfgFile(gv_PostExecPath);
}

public void OnPluginStart()
{
    g_PostExecPath = CreateConVar(
        "postExecPath",
        "",
        "Path to the cfg file to execute on server start",
        FCVAR_NONE,
        false,
        0.0,
        false,
        0.0);

    g_PostExecDelayToExec = CreateConVar(
        "postExecDelayToExec",
        "0.0",
        "Delay in seconds before executing the cfg file",
        FCVAR_NONE,
        true,
        0.0,
        false,
        0.0);

    g_PostExecRunOnMapStart = CreateConVar(
        "postExecRunOnMapStart",
        "0",
        "If 1, re-executes the cfg file on every map start",
        FCVAR_NONE,
        true,
        0.0,
        true,
        1.0);

    ReadVariables();
    RunExec();
}

public void OnMapStart()
{
    ReadVariables();
    if (!gv_PostExecRunOnMapStart)
        return;

    RunExec();
}

public Action Timer_ExecuteCfg(Handle timer)
{
    ExecuteCfgFile(gv_PostExecPath);
    return Plugin_Stop;
}

stock void ExecuteCfgFile(const char[] filePath)
{
    Handle file = OpenFile(filePath, "r");
    if (file == null)
    {
        PrintToServer("[PostExec] Failed to open file: %s", filePath);
        return;
    }

    char line[512];
    while (!IsEndOfFile(file) && ReadFileLine(file, line, sizeof(line)))
    {
        TrimString(line);

        if (line[0] == '\0' || StrContains(line, "//") == 0)
            continue;

        int commentIndex = StrContains(line, "//");
        if (commentIndex != -1)
            line[commentIndex] = '\0';

        TrimString(line);

        if (line[0] != '\0')
            ServerCommand("%s", line);
    }

    CloseHandle(file);
    PrintToServer("[PostExec] Finished executing: %s", filePath);
}