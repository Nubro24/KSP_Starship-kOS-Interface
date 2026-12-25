# KSP Starship kOS Interface
- A **kOS Interface** for the **Starship Expansion Project** in Kerbal Space Program

> [!IMPORTANT]
> This Script is <ins>not</ins> for *new* KSP players and requires thorough knowledge about KSP basics.


![Alt text](/Infographic.png)

User guide: [Wiki](https://github.com/Janus1992/KSP_Starship-kOS-Interface/wiki)

### Credits:
- Original Script: ***Janus92***
- Vehicle pictograms: *Vista, **domino_playz**, Recoleto*


## Current State:
- Ship and Booster landings/catches are fairly stable, with random inconsistencies here and there
- This fork is currently worked on by Nubro.

### Known Issues:
- Ship Catches might be inconsistent in certain scenarios
- **Multiple ships/towers of the same name:**
    - Can cause issues where the wrong ship gets loaded during launch.
- Booster come short of a tower catch, due to descent aero glitches
- Engines are engaged and gimballing during re-entry. This is important for the scripts to be able to read pitch commands.
- **Occasionally there may be glitches in the script, like not finding a suitable trajectory (circulating the orbit helps mostly) or crashing on something silly. There's usually not a lot I can do about these things. Sorry..**


## Requirements:
- KSP version 1.12.5
- KSP language set to **English**
- Stock-size Kerbin or Real Solar System or KSRSS or SigmaDimensions (2.5-2.7x) or SOL
- Starship Expansion Project - [github](https://github.com/Kari1407/Starship-Expansion-Project/releases) - *compatible with v3.2.1* (3.3.2 on Dev branch)
    - with ***all*** dependencies
- Starship Launch Expansion - [github](https://github.com/SAMCG14/StarshipLaunchExpansion/tree/Experimental) - *Experimental branch recommended*
- F346's GSE (Starship Pad B) - [github](https://github.com/f346-KSP/F3s-GSE/releases/tag/V2.1)
- kOS - [github](https://github.com/KSP-KOS/KOS/releases) - [Forum](https://forum.kerbalspaceprogram.com/index.php?/topic/165628-ksp-1101-and-111-kos-v1310-kos-scriptable-autopilot-system/)
- Trajectories - [github](https://github.com/neuoy/KSPTrajectories/releases) - [Forum](https://forum.kerbalspaceprogram.com/index.php?/topic/162324-18-112x-trajectories-v241-2021-06-27-atmospheric-predictions/)
- Kopernicus - [github](https://github.com/Kopernicus/Kopernicus/releases)
- Community Resource Pack - [github](https://github.com/UmbraSpaceIndustries/CommunityResourcePack/releases)
### Recommended:
- HangarExtender - [github](https://github.com/linuxgurugamer/FShangarExtender/releases)
- HullcamVDS - [github](https://github.com/linuxgurugamer/HullcamVDSContinued/releases)
- Of Course I Still Love You (for multiple Camera Views on your Screen *using HullcamVDS*) - [github](https://github.com/jrodrigv/OfCourseIStillLoveYou/releases)
### Supported:
- Testflight -  [github](https://github.com/KSP-RO/TestFlight/releases)

### Known Incompatiblilities:
- TweakableEverything
- FerramAerospaceResearch (FAR)
- Realism Overhaul (RO)
- Xyphos Aerospace
- Physics Range Extender
- Stage Recovery
- PEKKA's Starship Pack
- Atmospheric Autopilot
- RSS Adapter
- Persistent Thrust
- KSP Retooled

## Installation:
- **Download and install all requirements listed above.**
- Download the latest release .zip
- Extract the contents to a folder.
- Move the contents of the _/Kerbal Space Program_ folder (_GameData_ and _Ships_ folders) into your /Kerbal Space Program folder (and overwrite if you are updating).

- **You need to create a new craft file if the provided ones aren't what your looking for** ( [Tutorial](https://github.com/Nubro24/KSP_Starship-kOS-Interface/blob/main/HowToMakeACraftFile.md) )

**Correct folder structure:**
  - _Kerbal Space Program/GameData/StarshipInterface_    (location of the patch)
  - _Kerbal Space Program/Ships/Script_                  (here the kOS scripts are saved)
  - _Kerbal Space Program/Ships/VAB_                     (location of the .craft files)
      - you can also move the .craft files you need directly to your main save
        ( *_Kerbal Space Program/saves/<saveTitle>/Ships/VAB_* )


> [!IMPORTANT]
> - Use the provided .craft files (e.g. _Starship Cargo_) located inside the stock craft category in the VAB's vessel loading menu (left hand side). This needs _stock vehicles_ enabled in your savegame.
> - Real Solar System: use _Starship ... Real Size_.
> - If you want to create your own craft, use [the guide](https://github.com/Nubro24/KSP_Starship-kOS-Interface/blob/main/HowToMakeACraftFile.md) for important info

![Alt text](/Howtoloadcrafts.png)




### Bug support guide:
- First **carefully** read this whole page! Remember there is no such thing as perfect code, and there will be errors that happen either due my scripts or just because of KSP and its unpredictability. If errors happen consistently, try the following:
- Remove SEP/SLE/Interface and reinstall from the links above.
- Move all unnecessary mods away from _/gamedata_ temporarily.
- Keep the kOS CPUs open (right hand side) and screenshot any errors.
- Either:
    - File an issue on github, or
    - Write Nubro on: SEP Discord or private message (nubro._.)
- **Be sure to describe the problem as accurately as possible and add screenshots/videos.**
- Looking forward to your bugs!


## Demo Videos:
#### Launch + Booster Landing (RSS)
[![Demo Video](http://img.youtube.com/vi/w-loEI4gUKw/0.jpg)](http://www.youtube.com/watch?v=w-loEI4gUKw)
#### Booster Landing Gridfin Cam (Stock)
[![Demo Video 2](http://img.youtube.com/vi/XFetKa4sLSM/0.jpg)](http://www.youtube.com/watch?v=XFetKa4sLSM)


## Planned Features:
- Ship Landings with sub-meter precision
- better Ship Catch Abort
- IFT - Flight profile option
- Ship High Altitude Flight Tests
- Implement unused Heat Pictograms
- Rendezvous Maneuver

### Planned/Suggested Features for later:
- Flight Experiments:
    - Force Go for Catch
    - High Booster Reentry AoA (custom setting)
- Ship Go Nogo UI
- Ship Landing on Barge/Drone-Ship
- Custom Booster Offshore Landing Height
- Custom Hover Time
- Custom Offshore distance to Shore
- High Engine Outage during Boostback --> BB abort and land anywhere


> [!NOTE]
> ### By the author (Janus92):
> This has been a pet project of mine since around May 2021, and I had a lot of fun making and using this Interface. I hope you will too! Let me know what you think! I thank all the mod makers whose work I have been able to rely on, and without whom none of this would have been possible. Especially I want to thank Kari, Sofie, all others that have contributed to SEP and SAMCG14 for his work on SLE.
>
> ### By the editor (Nubro):
> This work has mostly been done by Janus in the original script. My Edit mainly focuses on bringing back functionality, ~~while not rewriting the script~~ adding more features and improving guidance.
> About 4k of the 24k lines of code are vibe coded with Claude (still took a lot of work on my end to make it work, so I wouldnt call it AI slop)


#### If you want to support what I'm doing
> [Patreon](https://patreon.com/Nubro?utm_medium=unknown&utm_source=join_link&utm_campaign=creatorshare_creator&utm_content=copyLink)
