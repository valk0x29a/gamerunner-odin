package main

import rl "vendor:raylib"

GetGrenadeText :: proc() -> cstring
{
    if(equippedGrenade == decoy) { return "Decoy"; }
    if(equippedGrenade == freezingGrenade) { return "Freezing Grenade"; }
    if(equippedGrenade == explosiveGrenade) { return "Explosvie Grenade"; }
    else { return "Not a Grenade!!!"; }
}


DrawPlayerHUD :: proc()
{
    waveText : cstring;
    if(nextWaveTimer > 0)
    {
        waveText = rl.TextFormat("    Next Wave starts in: %.1fs", nextWaveTimer);
        rl.DrawText("Press 'K' to skip the Interwave", 425, 60, 20, rl.RED);
    }
    else
    {
        waveText = rl.TextFormat("Current Wave: %d / Enemies left: %d", currentWaveIndex, enemiesCount);
    }
    rl.DrawText(waveText, 325, 20, 40, rl.RED);

    rl.DrawText(rl.TextFormat("Number of Dashes: %d", player.numberOfDashes), 550, 670, 20, rl.RED);
    rl.DrawText(rl.TextFormat("Player Health: %d", player.health), 25, 685, 20, rl.RED);
    rl.DrawText(rl.TextFormat("Cash: %d", playerCash), 25, 25, 20, rl.RED);
    text : cstring = player.reloadCooldown > 0 ? "Reloading..." : rl.TextFormat("Ammo: %d/%d", equippedWeapon.ammoCount, GetTemplate(equippedWeapon.templateIndex).ammoCount);
    rl.DrawText(text, 1155, 685, 20, rl.RED);
    rl.DrawText(equippedWeapon == handgun ? "Handgun" : GetItemName(equippedWeapon.buttonIndex), 1155, 660, 20, rl.RED);
    if(equippedGrenade != nil)
    {
        rl.DrawText(rl.TextFormat("Equipped Grenade:\n %s", GetGrenadeText()), 1080, 595, 20, rl.RED);
        rl.DrawText(rl.TextFormat("Count: %d", equippedGrenade.count), 1125, 635, 20, rl.RED);
    }
    if(isExploderUnlocked)
    {
        exploderText : cstring = exploder.attackCooldown <= 0 ? "Exploder ready" : rl.TextFormat("Exploder ready in %.1fs", exploder.attackCooldown);
        rl.DrawText(exploderText, 25, 655, 20, rl.RED);
    }
}

DrawDamageTexts :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(!entities[i].isUI) { continue; }
        if(entities[i].type == UI_DAMAGE_TEXT)
        {
            rl.DrawText(rl.TextFormat("-%d", entities[i].attackDamage), i32(entities[i].position.x), i32(entities[i].position.y), 20, entities[i].defaultColor);
            continue;
        }
    }
}

DrawUpgraderUI :: proc()
{
    if(!isUpgraderUIActive) { return; }
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(!entities[i].isUI) { continue; }
        if(entities[i].type == UI_UPGRADER_IMAGE)
        {
            rl.DrawRectangleV(entities[i].position, entities[i].size, entities[i].defaultColor);
            continue;
        }

        if(entities[i].type == UI_UPGRADER_BUTTON)
        {
            upgradeIndex : int = entities[i].buttonIndex;
            isUpgradeAvailable : bool = GetUpgradeCost(upgradeIndex) <= playerCash;
            outputColor := entities[i].damagedColor;
            if(isUpgradeAvailable)
            {
                outputColor = entities[i].damagedCooldown > 0 ? entities[i].damagedColor : entities[i].defaultColor;
            }

            buttonPos := entities[i].position;
            rl.DrawRectangleV(buttonPos, entities[i].size, outputColor);
            rl.DrawText(GetUpgradeButtonText(upgradeIndex), i32(buttonPos.x) + 12, i32(buttonPos.y) + 22, 20, rl.RED);

            upgradeCost := GetUpgradeCost(upgradeIndex);
            detailsText : cstring = "Upgrade Maximazed";
            if(upgradeCost < max(int))
            {
                detailsText = rl.TextFormat("Cash Required: %d", upgradeCost);
            }

            rl.DrawText(detailsText, i32(buttonPos.x) + 24, i32(buttonPos.y) + 44, 12, rl.RED);

            if(isMouseInside(&entities[i]) && rl.IsMouseButtonPressed(rl.MouseButton.LEFT) && isUpgradeAvailable)
            {
                entities[i].buttonCallback(&entities[i]);
            }
            continue;
        }
        buyIndex : int = entities[i].buttonIndex;
        isBuyAvailable : bool = GetPrice(buyIndex) <= playerCash || (IsBought(buyIndex) != nil && IsBought(buyIndex)^ && GetBuyItem(buyIndex)^.canBeEquipped);
        outputColor := entities[i].damagedColor;
        if(isBuyAvailable)
        {
            outputColor = entities[i].damagedCooldown > 0 ? entities[i].damagedColor : entities[i].defaultColor;
        }
        buttonPos := entities[i].position;
        rl.DrawRectangleV(buttonPos, entities[i].size, outputColor);

        text : cstring = IsBought(buyIndex) != nil && IsBought(buyIndex)^ && GetBuyItem(buyIndex)^.canBeEquipped ? "Equip " : "Buy";
        rl.DrawText(rl.TextFormat("%s %s", text, GetItemName(buyIndex)), i32(buttonPos.x) + 12, i32(buttonPos.y) + 22, 20, rl.RED);

        buyCost : int = GetPrice(buyIndex);
        detailsText : cstring = rl.TextFormat("%s Accquired", GetItemName(buyIndex));
        if(IsBought(buyIndex) == nil || !(IsBought(buyIndex)^ && GetBuyItem(buyIndex)^.canBeEquipped)) // NAND = OR of Negatives
        {
            detailsText = rl.TextFormat("Cash Required: %d", buyCost);
        }
        if(GetBuyItem(buyIndex)^.canBeEquipped && inventorySecondSlot == GetBuyItem(buyIndex))
        {
            detailsText = rl.TextFormat("%s Equipped", GetItemName(buyIndex));
        }

        rl.DrawText(detailsText, i32(buttonPos.x) + 24, i32(buttonPos.y) + 44, 12, rl.RED);

        if(isMouseInside(&entities[i]) && rl.IsMouseButtonPressed(rl.MouseButton.LEFT) && isBuyAvailable)
        {
            entities[i].buttonCallback(&entities[i]);
        }
    }
    rl.DrawText("Sharpener", 532 + 48, 108, 20, rl.RED);
    rl.DrawText("Shotgun", 744 + 52, 108, 20, rl.RED);
}

Upgrade :: proc(thisButton : ^entity)
{
    upgradeIndex : int = thisButton^.buttonIndex;
    thisButton.damagedCooldown = GetTemplate(thisButton.templateIndex).damagedCooldown;
    // ^int currentUpgrade = GetCurrentUpgrade(upgradeIndex);
    // int upgradesCount = GetUpgradesCount(upgradeIndex);
    // if(currentUpgrade^ < upgradesCount-1)
    // {
    //     playerCash -= GetUpgradeCost(upgradeIndex);
    //     (currentUpgrade^) += 1;
    //     SetUpgrades();
    // }
}

BuyOrEquip :: proc(thisButton : ^entity)
{
    // int buyIndex = thisButton->buttonIndex;
    //
    // thisButton->damagedCooldown = GetTemplate(thisButton->templateIndex).damagedCooldown;
    //
    // bool* isBought = IsBought(buyIndex);
    // if(isBought != NULL)
    // {
    //     if(!(*isBought))
    //     {
    //         if(playerCash < GetPrice(buyIndex)) { return; }
    //         playerCash -= GetPrice(buyIndex);
    //         *isBought = true;
    //         if(buyIndex == 6)
    //         {
    //             thisButton->type = UI_UPGRADER_BUTTON;
    //             thisButton->buttonCallback = Upgrade;
    //             thisButton->buttonIndex = 8;
    //         }
    //     }
    // }
    // else
    // {
    //     if(playerCash < GetPrice(buyIndex)) { return; }
    //     playerCash -= GetPrice(buyIndex);
    // }
    // entity* item = GetBuyItem(buyIndex);
    // if(item == exploder) { return; }
    // if(item->canBeEquipped)
    // {
    //     inventorySecondSlot = item;
    // }
    // else
    // {
    //     item->count++;
    //     if(equippedGrenade == NULL)
    //     {
    //         equippedGrenade = item;
    //     }
    // }
}

SpawnUI :: proc()
{
    upgraderUIBackground := basicTemplate;
    upgraderUIBackground.size = Vector2(1280, 720);
    upgraderUIBackground.defaultColor = rl.Color{128, 128, 128, 128};
    upgraderUIBackground.type = UI_UPGRADER_IMAGE;
    upgraderUIBackground.isUI = true;
    addEntity(upgraderUIBackground);

    upgradeButtonTemplate := GetUpgradeButtonTemplate();
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(320, 144), Vector2(208, 64));
    upgradeButtonTemplate.buttonIndex = 0; // handgun
    addEntity(upgradeButtonTemplate);
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(970, 144), Vector2(192, 64));
    upgradeButtonTemplate.buttonIndex = 1; // dash
    addEntity(upgradeButtonTemplate);
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(970, 224), Vector2(224, 64));
    upgradeButtonTemplate.buttonIndex = 2; // max health
    addEntity(upgradeButtonTemplate);
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(532, 224), Vector2(208, 64));
    upgradeButtonTemplate.buttonIndex = 3; // sharpener magazine
    addEntity(upgradeButtonTemplate);
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(532, 304), Vector2(208, 64));
    upgradeButtonTemplate.buttonIndex = 4; // sharpener damage
    addEntity(upgradeButtonTemplate);
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(744, 224), Vector2(208, 64));
    upgradeButtonTemplate.buttonIndex = 5; // shotgun magazine
    addEntity(upgradeButtonTemplate);
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(744, 304), Vector2(208, 64));
    upgradeButtonTemplate.buttonIndex = 6; // shotgun cooldown
    addEntity(upgradeButtonTemplate);
    SetStartPositionAndSize(&upgradeButtonTemplate, Vector2(744, 384), Vector2(244, 64));
    upgradeButtonTemplate.buttonIndex = 7; // shotgun pellets amount
    addEntity(upgradeButtonTemplate);

    buyButtonTemplate := GetBuyButtonTemplate();
    SetStartPositionAndSize(&buyButtonTemplate, Vector2(532, 144), Vector2(208, 64));
    buyButtonTemplate.buttonIndex = 0; // sharpener
    addEntity(buyButtonTemplate);
    SetStartPositionAndSize(&buyButtonTemplate, Vector2(744, 144), Vector2(208, 64));
    buyButtonTemplate.buttonIndex = 1; // shotgun
    addEntity(buyButtonTemplate);
    SetStartPositionAndSize(&buyButtonTemplate, Vector2(102, 144), Vector2(208, 64));
    buyButtonTemplate.buttonIndex = 3; // decoy
    addEntity(buyButtonTemplate);
    SetStartPositionAndSize(&buyButtonTemplate, Vector2(102, 224), Vector2(244, 64));
    buyButtonTemplate.buttonIndex = 4; // freezing grenade
    addEntity(buyButtonTemplate);
    SetStartPositionAndSize(&buyButtonTemplate, Vector2(102, 304), Vector2(244, 64));
    buyButtonTemplate.buttonIndex = 5; // explosive grenade
    addEntity(buyButtonTemplate);
    SetStartPositionAndSize(&buyButtonTemplate, Vector2(970, 304), Vector2(208, 64));
    buyButtonTemplate.buttonIndex = 6; // exploder
    addEntity(buyButtonTemplate);
}

