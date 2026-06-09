#include <sourcemod>
#include <sdktools>

#pragma semicolon 1
#pragma newdecls required

public Plugin myinfo =
{
    name = "Pov Tank",
    author = "Shan",
    description = "在战役模式中，玩家可以通过指令切换到Tank视角",
    version = "1.0.0",
    url = ""
};

public void OnPluginStart()
{
    RegConsoleCmd("sm_pvtank", Command_PvTank, "切换到Tank视角");
    AutoExecConfig(true, "povtank");
}

public void OnConfigsExecuted()
{
    PrintToServer("[寄寄の家 - PovTank] 该插件已重载成功");
}

int FindTank()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && IsPlayerAlive(i) && GetClientTeam(i) == 3)
        {
            if (GetEntProp(i, Prop_Send, "m_zombieClass") == 8)
                return i;
        }
    }
    return -1;
}

public Action Command_PvTank(int client, int args)
{
    if (client == 0)
    {
        ReplyToCommand(client, "\x03[寄寄の家-PovTank] \x01你当前无法使用该命令");
        return Plugin_Handled;
    }

    if (!IsClientInGame(client))
        return Plugin_Handled;

    // 检查是否是死亡的幸存者
    if (GetClientTeam(client) != 2)
    {
        ReplyToCommand(client, "\x03[寄寄の家-PovTank] \x01你当前无法使用该命令");
        return Plugin_Handled;
    }

    if (IsPlayerAlive(client))
    {
        ReplyToCommand(client, "\x03[寄寄の家-PovTank] \x01你当前无法使用该命令");
        return Plugin_Handled;
    }

    // 查找Tank
    int tank = FindTank();
    if (tank <= 0)
    {
        ReplyToCommand(client, "\x03[寄寄の家-PovTank] \x01当前没有 \x04Tank");
        return Plugin_Handled;
    }

    // 强制设置观察目标为Tank（不切换队伍）
    SetEntPropEnt(client, Prop_Send, "m_hObserverTarget", tank);

    char tankName[MAX_NAME_LENGTH];
    if (!IsFakeClient(tank))
    {
        GetClientName(tank, tankName, sizeof(tankName));
    }
    else
    {
        strcopy(tankName, sizeof(tankName), "AI");
    }

    ReplyToCommand(client, "\x03[寄寄の家-PovTank] \x01已切换到Tank视角，操控者: \x04%s", tankName);

    return Plugin_Handled;
}
