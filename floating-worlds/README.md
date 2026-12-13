# Pet Hunters floating worlds

The Studio place already contains the migration. Scripts 01 through 04 document the one-time conversion from the original map. They build the islands, update travel, round the shorelines and replace the temporary expansion with separated cliff islands. All default to a dry run. Do not run them again to add a world.

## Perimeters and visibility

11-PlazaValley replaced the outer cloud wall from 10-CloudHorizon with layered mountains, a two-stage waterfall and a stone arch. The previous outer wall is in ServerStorage.BeforeValley_1797154461. The model keeps the name SkyHarbor.CloudHorizon so BiomeIsolation hides it while hunting. Check-CloudHorizon samples the outer mountain range every quarter degree. ServerStorage.BeforeCloudHorizon_1797152515 holds the earlier visibility script.

09-Sanctuary built the central plaza scenery and persistent edge guard under SkyHarbor. BiomeIsolation watches PetHuntersMap.Worlds at runtime. It hides all catching islands at the plaza and shows only the current island while hunting. The prior script is in ServerStorage.BeforeSkySanctuary_1797151078. Check-Sanctuary measures the guard, plot clearance and cloud coverage.

06-ForestBoundary adds a persistent invisible collision ring and aligns the forest hunting area with its inner edge. The earlier ShoreWidths value is saved as PreGuardWidths. Remove ForestBoundary and reset ShoreWidths if using this model for a differently shaped island.

05-Forest built WhisperingForest.Cloudcrest. Script 07 added Skyline and BiomeBoundary to worlds 2 through 6 using the same local footprint. Script 08 is a one-time Edit command that adds the volcanic caldera to world 4. All three changes are already applied.

StarterPlayerScripts.BiomeIsolation hides inactive worlds locally and restores the original atmosphere at the plaza. The previous LocalScript is archived in ServerStorage.BeforeBiomeIsolation_1797149078. Check-BiomeVisibility uses temporary models. Check-BiomeBoundaries checks the live walls, sightlines, bounds and gates in Edit mode. Expect 2880 collision hits, 1080 visual hits and zero inside misses per island.

## Add a world to the menu

Set the model's WorldId attribute to its new numeric ID. Replace Skyline or Cloudcrest with the new scenery. Keep the guard for the same layout or reshape it along with the hunting bounds. A new world automatically gets local visibility isolation. Add a BiomeIsolation profile for custom haze, density and color.

Use ReplicatedStorage.PetHunters.Config.WorldConfig. Append a row before the return. Keep all existing IDs and append consecutive IDs because profiles store the numbers as keys.

```luau
worlds[7] = {Name="New Island", InstanceName="Biome7", Price=0, Available=false}
```

The Worlds tab lists the entry as Coming soon. No menu edits are needed. All six existing worlds remain free. For a paid world the existing cash unlock flow requires ownership of the previous world. The creator access override bypasses cash unlocks.

## Make it playable

1. In Edit mode create a Model under Workspace.Worlds named Biome7. You can duplicate a current island, rename it and move the entire model into open space. Keep all geometry inside the model and leave a wide gap to existing worlds. Use the Model pivot to move its markers with the terrain.
2. Include three direct child parts named Arrival, ReturnGate and HuntingBounds. Anchor them, make them transparent and turn off collision, touch and query. Orient Arrival into the island above a clear floor, inside HuntingBounds and away from the portal trigger. Center ReturnGate across the portal at character root height with its local Z axis perpendicular to the opening. WorldService checks the character root within 6 studs on either side and 3 studs in front or behind. Walking in returns the player to the plaza without a prompt. Copy a PortalFX model for the visual.
3. Size and rotate HuntingBounds to contain the catching region. Keep ShoreWidths if you copy the same shape. This JSON array contains one pair of positive left and right distances from local X = 0 for each equal-depth strip, ordered from minimum to maximum local Z. Update it if you change the shoreline. For a rectangular island, remove ShoreWidths, HalfWidthSlope and WidthAtCenter. Keep active hunting areas separate.
4. Mark anchored horizontal ground parts with the boolean attribute SpawnFloor set to true and CanQuery enabled. Set SpawnFloor to false to exclude a legacy surface. Keep landing space and open ground clear of large obstacles.
5. Add supported pets and visuals with WorldId = 7 in PetConfig. If Weights is omitted, all pets matching this ID are eligible. To restrict the roster, specify Weights with valid species keys set to 1. Verify rarity settings and capture previews.
6. Set Available=true and start a fresh session. The server reads the model at startup. No plaza rebuild or hardcoded coordinate edits are needed. A world with missing markers, missing species or no spawn sites stays unavailable.

## Play checklist

- Check that all six plots, practice stations, shops and leaderboards remain accessible.
- Open Worlds from either side. Scroll to Mushroom Swamp. Travel to each destination, including the reef and snow.
- Check arrival, weather, goggles, local species, catching, and the backpack meter. The radar P marker should point to that island's portal.
- Return through a biome portal. The pack should retain its load at the plaza. Use Home to unload at the assigned plot.
- Try travel with streaming enabled and check for missing ground or delayed prompts. Check respawn, rejoining, and saved pets.
- Walk the perimeter, jump against the walls and zoom out from high ground. Check that all catching worlds remain hidden at the plaza and only the destination appears during travel. Try quick travel between worlds.
- Run the Edit checks when changing the catalog or island shape.

## Original copies

ServerStorage.BeforeFloatingIslands_1797144119 stores the old scenery, gate effects and loose details. ServerStorage.IslandScripts_1797144357 contains copies of changed scripts.

ServerStorage.BeforeRoundIslands_1797145017 contains the original wedge foundations, rear walls, hunting bounds and scripts from before the shoreline change.

ServerStorage.BeforeSkyCliffs_1797145551 stores the previous terrain, hunting bounds and OriginalPivot for each island. Check-Separation calculates a conservative horizontal gap between visible island parts excluding decorative mist. Run it after positioning a new island.
