#include <sourcemod>

public Plugin myinfo =
{
    name        = "Post Exec",
    author      = "LeandroTheDev",
    description = "Post exec function",
    version     = "1.0",
    url         = "https://github.com/LeandroTheDev/post_exec"
};

public void OnPluginStart()
{
    char path[PLATFORM_MAX_PATH] = "";
    char commandLine[2048];
    GetCommandLine(commandLine, sizeof(commandLine));

    char search[] = "-postExec";
    int        index    = StrContains(commandLine, search);

    if (index != -1)
    {
        index += strlen(search);

        // Skip any whitespace
        while (commandLine[index] == ' ')
        {
            index++;
        }

        // Now extract the path
        if (commandLine[index] == '"')
        {
            // Quoted path
            index++;    // skip the opening quote
            int i = 0;
            while (commandLine[index] != '\0' && commandLine[index] != '"' && i < sizeof(path) - 1)
            {
                path[i++] = commandLine[index++];
            }
            path[i] = '\0';
        }
        else
        {
            // Unquoted path
            int i = 0;
            while (commandLine[index] != '\0' && commandLine[index] != ' ' && i < sizeof(path) - 1)
            {
                path[i++] = commandLine[index++];
            }
            path[i] = '\0';
        }

        PrintToServer("[PostExec] Found path: %s", path);
        ExecuteCfgFile(path);
    }
    else
    {
        PrintToServer("[PostExec] No -postExec parameter found.");
    }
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

        // Ignore empty lines and comments
        if (line[0] == '\0' || StrContains(line, "//") == 0)
            continue;

        // Strip inline comments
        int commentIndex = StrContains(line, "//");
        if (commentIndex != -1)
            line[commentIndex] = '\0';

        TrimString(line);

        if (line[0] != '\0')
        {
            ServerCommand("%s", line);
        }
    }

    CloseHandle(file);
    PrintToServer("[PostExec] Finished executing: %s", filePath);
}