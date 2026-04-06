init()
{
    level.practiceBots = [];
    level.practiceSavedOrigin = undefined;
    level.practiceSavedAngles = (0, 0, 0);

    level thread onPlayerConnect();
}

onPlayerConnect()
{
    for (;;)
    {
        level waittill("connected", player);

        player thread setupPracticePlayer();
    }
}

setupPracticePlayer()
{
    self endon("disconnect");

    self.practiceMenuOpen = false;
    self.practiceMenuIndex = 0;
    self.practiceMenuState = "main";
    self.practiceMenuOptions = [];
    self.practiceHud = [];
    self.practiceMenuTitle = undefined;
    self.practiceMenuHelp = undefined;

    self thread onPlayerSpawned();
    self thread monitorPracticeMenu();
}

onPlayerSpawned()
{
    self endon("disconnect");

    for (;;)
    {
        self waittill("spawned_player");
        self thread createPracticeHint();
    }
}

createPracticeHint()
{
    if (isDefined(self.practiceHint))
    {
        self.practiceHint destroy();
    }

    self.practiceHint = newClientHudElem(self);
    self.practiceHint.horzAlign = "center";
    self.practiceHint.vertAlign = "bottom";
    self.practiceHint.alignX = "center";
    self.practiceHint.alignY = "bottom";
    self.practiceHint.x = 0;
    self.practiceHint.y = -52;
    self.practiceHint.fontScale = 1.2;
    self.practiceHint.alpha = 0.9;
    self.practiceHint setText("Practice Menu: D-Pad Up + X");

    self.practiceHint fadeOverTime(1.5);
    wait 4;
    self.practiceHint.alpha = 0;
}

monitorPracticeMenu()
{
    self endon("disconnect");

    for (;;)
    {
        if (!isAlive(self))
        {
            wait 0.05;
            continue;
        }

        if (self actionslotonebuttonpressed() && self useButtonPressed())
        {
            if (self.practiceMenuOpen)
            {
                self closePracticeMenu();
            }
            else
            {
                self openPracticeMenu();
            }

            wait 0.25;
        }

        if (!self.practiceMenuOpen)
        {
            wait 0.05;
            continue;
        }

        if (self actionslotonebuttonpressed())
        {
            self.practiceMenuIndex--;
            if (self.practiceMenuIndex < 0)
            {
                self.practiceMenuIndex = self.practiceMenuOptions.size - 1;
            }

            self refreshPracticeMenu();
            wait 0.16;
        }

        if (self actionslottwobuttonpressed())
        {
            self.practiceMenuIndex++;
            if (self.practiceMenuIndex >= self.practiceMenuOptions.size)
            {
                self.practiceMenuIndex = 0;
            }

            self refreshPracticeMenu();
            wait 0.16;
        }

        if (self useButtonPressed())
        {
            self executePracticeOption();
            wait 0.2;
        }

        if (self meleeButtonPressed())
        {
            self closePracticeMenu();
            wait 0.2;
        }

        wait 0.05;
    }
}

openPracticeMenu()
{
    self.practiceMenuOpen = true;
    self.practiceMenuIndex = 0;
    self.practiceMenuState = "main";
    self buildPracticeOptions();

    self buildPracticeMenuHud();
    self refreshPracticeMenu();
    self iPrintLnBold("Trickshot Practice Menu");
}

closePracticeMenu()
{
    self.practiceMenuOpen = false;
    self destroyPracticeMenuHud();
}

buildPracticeMenuHud()
{
    self destroyPracticeMenuHud();

    self.practiceMenuTitle = newClientHudElem(self);
    self.practiceMenuTitle.horzAlign = "left";
    self.practiceMenuTitle.vertAlign = "top";
    self.practiceMenuTitle.alignX = "left";
    self.practiceMenuTitle.alignY = "top";
    self.practiceMenuTitle.x = 24;
    self.practiceMenuTitle.y = 70;
    self.practiceMenuTitle.fontScale = 1.4;
    self.practiceMenuTitle.alpha = 1;
    self.practiceMenuTitle setText("Trickshot Practice");

    self.practiceMenuHelp = newClientHudElem(self);
    self.practiceMenuHelp.horzAlign = "left";
    self.practiceMenuHelp.vertAlign = "top";
    self.practiceMenuHelp.alignX = "left";
    self.practiceMenuHelp.alignY = "top";
    self.practiceMenuHelp.x = 24;
    self.practiceMenuHelp.y = 92;
    self.practiceMenuHelp.fontScale = 1.0;
    self.practiceMenuHelp.alpha = 0.8;
    self.practiceMenuHelp setText("D-Pad Up/Down = Move  |  X = Select  |  Melee = Close");

    for (i = 0; i < self.practiceMenuOptions.size; i++)
    {
        self.practiceHud[i] = newClientHudElem(self);
        self.practiceHud[i].horzAlign = "left";
        self.practiceHud[i].vertAlign = "top";
        self.practiceHud[i].alignX = "left";
        self.practiceHud[i].alignY = "top";
        self.practiceHud[i].x = 32;
        self.practiceHud[i].y = 120 + (i * 18);
        self.practiceHud[i].fontScale = 1.1;
        self.practiceHud[i].alpha = 0.9;
    }
}

refreshPracticeMenu()
{
    self buildPracticeOptions();

    if (self.practiceHud.size != self.practiceMenuOptions.size)
    {
        self buildPracticeMenuHud();
    }

    if (isDefined(self.practiceMenuTitle))
    {
        if (self.practiceMenuState == "main")
        {
            self.practiceMenuTitle setText("Trickshot Practice");
        }
        else if (self.practiceMenuState == "bots")
        {
            self.practiceMenuTitle setText("Trickshot Practice - Bots");
        }
        else if (self.practiceMenuState == "azza")
        {
            self.practiceMenuTitle setText("Trickshot Practice - Azza");
        }
    }

    for (i = 0; i < self.practiceMenuOptions.size; i++)
    {
        prefix = "  ";

        if (i == self.practiceMenuIndex)
        {
            prefix = "^2> ";
        }

        if (isDefined(self.practiceHud[i]))
        {
            self.practiceHud[i] setText(prefix + self.practiceMenuOptions[i]);
        }
    }
}

destroyPracticeMenuHud()
{
    for (i = 0; i < self.practiceHud.size; i++)
    {
        if (isDefined(self.practiceHud[i]))
        {
            self.practiceHud[i] destroy();
        }
    }

    if (isDefined(self.practiceMenuTitle))
    {
        self.practiceMenuTitle destroy();
        self.practiceMenuTitle = undefined;
    }

    if (isDefined(self.practiceMenuHelp))
    {
        self.practiceMenuHelp destroy();
        self.practiceMenuHelp = undefined;
    }

    self.practiceHud = [];
}

executePracticeOption()
{
    option = self.practiceMenuOptions[self.practiceMenuIndex];

    if (self.practiceMenuState == "main")
    {
        switch (option)
        {
            case "Bots":
                self.practiceMenuState = "bots";
                self.practiceMenuIndex = 0;
                break;

            case "Azza":
                self.practiceMenuState = "azza";
                self.practiceMenuIndex = 0;
                self iPrintLnBold("Azza trickshot menu opened.");
                break;
        }
    }
    else if (self.practiceMenuState == "bots")
    {
        switch (option)
        {
            case "Spawn Bot":
                self spawnPracticeBot();
                break;

            case "Freeze Nearest Bot":
                self freezeNearestPracticeBot();
                break;

            case "Unfreeze All Bots":
                self unfreezeAllPracticeBots();
                break;

            case "Save Setup Point":
                self savePracticePoint();
                break;

            case "Move Nearest Bot To Save":
                self moveNearestBotToSavedPoint();
                break;

            case "Place Nearest Bot In Front":
                self placeNearestBotInFront();
                break;

            case "Remove All Practice Bots":
                self clearPracticeBots();
                break;

            case "Back":
                self.practiceMenuState = "main";
                self.practiceMenuIndex = 0;
                break;
        }
    }
    else if (self.practiceMenuState == "azza")
    {
        switch (option)
        {
            case "Snap To Save":
                self movePlayerToSavedPoint();
                break;

            case "Face Nearest Bot":
                self faceNearestPracticeBot();
                break;

            case "180 Turn":
                self addPlayerYaw(180);
                break;

            case "90 Left":
                self addPlayerYaw(-90);
                break;

            case "90 Right":
                self addPlayerYaw(90);
                break;

            case "Blank":
                self iPrintLnBold("Azza menu ready for new options.");
                break;

            case "Back":
                self.practiceMenuState = "main";
                self.practiceMenuIndex = 0;
                break;
        }
    }

    self refreshPracticeMenu();
}

buildPracticeOptions()
{
    self.practiceMenuOptions = [];

    if (self.practiceMenuState == "main")
    {
        self.practiceMenuOptions[0] = "Bots";
        self.practiceMenuOptions[1] = "Azza";
    }
    else if (self.practiceMenuState == "bots")
    {
        self.practiceMenuOptions[0] = "Spawn Bot";
        self.practiceMenuOptions[1] = "Freeze Nearest Bot";
        self.practiceMenuOptions[2] = "Unfreeze All Bots";
        self.practiceMenuOptions[3] = "Save Setup Point";
        self.practiceMenuOptions[4] = "Move Nearest Bot To Save";
        self.practiceMenuOptions[5] = "Place Nearest Bot In Front";
        self.practiceMenuOptions[6] = "Remove All Practice Bots";
        self.practiceMenuOptions[7] = "Back";
    }
    else if (self.practiceMenuState == "azza")
    {
        self.practiceMenuOptions[0] = "Snap To Save";
        self.practiceMenuOptions[1] = "Face Nearest Bot";
        self.practiceMenuOptions[2] = "180 Turn";
        self.practiceMenuOptions[3] = "90 Left";
        self.practiceMenuOptions[4] = "90 Right";
        self.practiceMenuOptions[5] = "Blank";
        self.practiceMenuOptions[6] = "Back";
    }

    if (self.practiceMenuIndex >= self.practiceMenuOptions.size)
    {
        self.practiceMenuIndex = 0;
    }
}

spawnPracticeBot()
{
    bot = addTestClient();

    if (!isDefined(bot))
    {
        self iPrintLnBold("Could not spawn test client.");
        return;
    }

    bot.isPracticeBot = true;
    level.practiceBots[level.practiceBots.size] = bot;

    bot notify("menuresponse", "team_marinesopfor", "autoassign");
    wait 0.2;
    bot notify("menuresponse", "changeclass", "class1");
    wait 0.4;

    if (isAlive(bot))
    {
        bot.maxhealth = 99999;
        bot.health = bot.maxhealth;
        bot freezeControls(true);
        bot.sessionstate = "playing";
    }

    self iPrintLnBold("Practice bot spawned.");
}

freezeNearestPracticeBot()
{
    bot = self getNearestPracticeBot();

    if (!isDefined(bot))
    {
        self iPrintLnBold("No tracked bot nearby.");
        return;
    }

    bot freezeControls(true);
    bot.maxhealth = 99999;
    bot.health = bot.maxhealth;
    self iPrintLnBold("Nearest bot frozen.");
}

unfreezeAllPracticeBots()
{
    count = 0;

    for (i = 0; i < level.practiceBots.size; i++)
    {
        bot = level.practiceBots[i];

        if (!isDefined(bot))
        {
            continue;
        }

        bot freezeControls(false);
        count++;
    }

    self iPrintLnBold("Unfroze " + count + " bot(s).");
}

savePracticePoint()
{
    level.practiceSavedOrigin = self.origin;
    level.practiceSavedAngles = self.angles;
    self iPrintLnBold("Saved current setup point.");
}

moveNearestBotToSavedPoint()
{
    bot = self getNearestPracticeBot();

    if (!isDefined(bot))
    {
        self iPrintLnBold("No tracked bot nearby.");
        return;
    }

    if (!isDefined(level.practiceSavedOrigin))
    {
        self iPrintLnBold("Save a setup point first.");
        return;
    }

    bot setOrigin(level.practiceSavedOrigin);
    bot.angles = level.practiceSavedAngles;
    bot freezeControls(true);

    self iPrintLnBold("Moved nearest bot to saved point.");
}

placeNearestBotInFront()
{
    bot = self getNearestPracticeBot();

    if (!isDefined(bot))
    {
        self iPrintLnBold("No tracked bot nearby.");
        return;
    }

    forward = anglestoforward(self.angles);
    targetOrigin = self.origin + (forward * 140);
    targetOrigin = (targetOrigin[0], targetOrigin[1], self.origin[2]);

    bot setOrigin(targetOrigin);
    bot.angles = (0, self.angles[1] + 180, 0);
    bot freezeControls(true);

    self iPrintLnBold("Placed nearest bot in front.");
}

clearPracticeBots()
{
    removed = 0;

    for (i = 0; i < level.practiceBots.size; i++)
    {
        bot = level.practiceBots[i];

        if (!isDefined(bot))
        {
            continue;
        }

        bot suicide();
        removed++;
    }

    level.practiceBots = [];
    self iPrintLnBold("Removed " + removed + " bot(s).");
}

getNearestPracticeBot()
{
    nearestBot = undefined;
    nearestDistance = 999999;

    for (i = 0; i < level.practiceBots.size; i++)
    {
        bot = level.practiceBots[i];

        if (!isDefined(bot) || !isAlive(bot))
        {
            continue;
        }

        distanceToBot = distance(self.origin, bot.origin);
        if (distanceToBot < nearestDistance)
        {
            nearestDistance = distanceToBot;
            nearestBot = bot;
        }
    }

    return nearestBot;
}

movePlayerToSavedPoint()
{
    if (!isDefined(level.practiceSavedOrigin))
    {
        self iPrintLnBold("Save a setup point first.");
        return;
    }

    self setOrigin(level.practiceSavedOrigin);
    self.angles = level.practiceSavedAngles;
    self iPrintLnBold("Moved to saved setup point.");
}

faceNearestPracticeBot()
{
    bot = self getNearestPracticeBot();

    if (!isDefined(bot))
    {
        self iPrintLnBold("No tracked bot nearby.");
        return;
    }

    lookAngles = vectorToAngles(bot.origin - self.origin);
    self.angles = (0, lookAngles[1], 0);
    self iPrintLnBold("Facing nearest bot.");
}

addPlayerYaw(amount)
{
    self.angles = (self.angles[0], self.angles[1] + amount, self.angles[2]);
}
