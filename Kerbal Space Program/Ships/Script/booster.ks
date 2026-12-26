wait until ship:unpacked.
set Scriptversion to "V3.6.1_Dev".

//<------------Telemtry Scale-------------->

set TScale to 1.

// 720p     -   0.67
// 1080p    -   1
// 1440p    -   1.33
// 2160p    -   2
//_________________________________________

set MissionName to "".
set showTelemetry to true.

set TFinstalled to false.
for engines in ship:engines {
    if engines:hasmodule("TestFlightCore") {set TFinstalled to true. break.}
}
print "TestFlight installed: "+TFinstalled.
wait 0.2.



if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("MissionName") {
        set MissionName to L["MissionName"].
    }
}

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("highSplash") {
        set highSplash to L["highSplash"].
    }
    else set highSplash to false.
}
else set highSplash to false.

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("Bl3LndProf") {
        set Bl3LndProf to L["Bl3LndProf"].
    }
    else set Bl3LndProf to false.
}
else set Bl3LndProf to false.

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("TelemetryScale") {
        set TScale to L["TelemetryScale"].
    }
}

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("showTelemetry") {
        set showTelemetry to L["showTelemetry"].
    }
} 

if homeconnection:isconnected {
    if config:arch {
        shutdown.
    }
    switch to 0.
    if exists("1:booster.ksm") {
        if homeconnection:isconnected {
            if open("0:booster.ks"):readall:string = open("1:/boot/booster.ks"):readall:string {}
            else {
                COMPILE "0:/booster.ks" TO "0:/booster.ksm".
                if homeconnection:isconnected {
                    copypath("0:booster.ks", "1:/boot/").
                    copypath("booster.ksm", "1:").
                    set core:BOOTFILENAME to "booster.ksm".
                    reboot.
                }
            }
        }
    }
    else {
        print "booster.ksm doesn't yet exist in boot.. creating..".
        COMPILE "0:/booster.ks" TO "0:/booster.ksm".
        copypath("0:booster.ks", "1:/boot/").
        copypath("booster.ksm", "1:").
        set core:BOOTFILENAME to "booster.ksm".
        reboot.
    }
}
    
set config:ipu to 800.

set devMode to true. // Disables switching to ship for easy quicksaving (@<0 vertical speed)
set LogData to false.
set ShipType to "".
set BoosterType to "".
set Block3Cluster to false.
set HSRType to "".
set Depot to false.
set starship to "xxx".
set ShipFound to false.
set LandSomewhereElse to false.
set idealVS to 0.
set LatCtrl to 0.
set LngCtrl to 0.
set LngError to 0.
set LatError to 0.
set ErrorVector to vCrs(north:vector,up:vector)*24000.
set BoosterFueled to false.
set RandomFlip to false.
set GoForCatch to false.
set MidEngCfg to list().
set missingCount to 0.
set inactiveCount to 0.
set GridfinLength to 0.
set RadarRatio to 5.
set ApproachAngle to 0.
set DumpVentNotCore to false.
set ClusterSet to false.
set CH4set to false.
set ResetNeeded to false.
set FNBBooster to false.
set DecelFactor to 1.
set ctr0fail to false.
set ctr1fail to false.
set ctr2fail to false.
set PadB to false.

set GFset to false.
set ECset to false.
set BTset to false.
set HSset to false.
for part in ship:parts {
    if part:name:contains("SEP.25.BOOSTER.CORE") and not BTset {
        set BoosterType to "Block2".
        set BoosterCore to part.
        set bLOXTank to part.
        set bCH4Tank to part.
        set bCMNDome to part.
        set FWD to part.
        set DumpVents to list().
        set ModulesFound to false.
        set x to 0.
        until x > part:modules:length-1 or ModulesFound {
            if part:getmodulebyindex(x):name = "ModuleEnginesFX" {
                DumpVents:add(part:getmodulebyindex(x)).
                set ModulesFound to true.
                break.
            }
            set x to x+1.
        }
        set BTset to true.
        set SinglePartBooster to true.
    }
    if part:name:contains("SEP.26.BOOSTER.CORE") and not BTset {
        set BoosterType to "Block3".
        set BoosterCore to part.
        set bLOXTank to part.
        set bCH4Tank to part.
        set bCMNDome to part.
        set FWD to part.
        set HSR to part.
        set HSRType to "Block3".
        set Bl3LndProf to true.
        set RandomFlip to false.
        set DumpVents to list().
        set ModulesFound to false.
        set x to 0.
        until x > part:modules:length-1 or ModulesFound {
            if part:getmodulebyindex(x):name = "ModuleEnginesFX" {
                DumpVents:add(part:getmodulebyindex(x)).
                set ModulesFound to true.
                break.
            }
            set x to x+1.
        }
        set BTset to true.
        set SinglePartBooster to true.
    }
    if part:name:contains("FNB.BL3.BOOSTERLOX") and not BTset {
        set BoosterType to "Block3".
        set Bl3LndProf to true.
        set bLOXTank to part.
        if not ECset set BoosterEngines to ship:partsnamed("FNB.BL3.BOOSTERLOX").
        set BoosterCore to part.
        set DumpVents to list().
        set ModulesFound to false.
        set x to 0.
        when defined bCMNDome then {
            until x > bCMNDome:modules:length-1 or ModulesFound {
                if bCMNDome:getmodulebyindex(x):name = "ModuleEnginesFX" {
                    DumpVents:add(bCMNDome:getmodulebyindex(x)).
                    set ModulesFound to true.
                    break.
                }
                set x to x+1.
            }
        }
        set BTset to true.
        set SinglePartBooster to false.
    }
    if part:name:contains("FNB.BL3.BOOSTER") and not part:name:contains("HSR") and not part:name:contains("FIN") and not part:name:contains("CH4") and not part:name:contains("LOX") and not part:name:contains("CMN") {
        set BoosterType to "Block3".
        set bCH4Tank to part.
        set bCMNDome to part.
        set FWD to part.
        set bLOXTank to part.
        set BoosterCore to part.
        if not ECset set BoosterEngines to ship:partsnamed("FNB.BL3.BOOSTER").
        set BTset to true.
        set SinglePartBooster to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERLOX") and not BTset {
        set BoosterType to "Block1".
        set Bl3LndProf to false.
        set bLOXTank to part.
        set BoosterCore to part.
        set DumpVentNotCore to true.
        when defined bCMNDome then {
            set DumpVents to list(False).
            set ModulesFound to false.
            set x to 0.
            until x > bCMNDome:modules:length-1 or ModulesFound {
                if bCMNDome:getmodulebyindex(x):name = "ModuleEnginesFX" {
                    DumpVents:add(bCMNDome:getmodulebyindex(x)).
                    set DumpVents[0] to bCMNDome:getmodulebyindex(x).
                    set ModulesFound to true.
                    break.
                }
                set x to x+1.
            }
        }
        set BTset to true.
        set SinglePartBooster to false.
    }
    if part:name:contains("FNB.BL3.BOOSTERCH4") {
        set bCH4Tank to part.
        set FWD to part.
    }
    if part:name:contains("FNB.BL3.BOOSTERCMN") {
        set bCMNDome to part.
    }
    if part:name:contains("FNB.BL1.BOOSTERCH4") {
        set bCH4Tank to part.
        set FWD to part.
        set CH4set to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERCMN") {
        set bCMNDome to part.
    }
    if part:name:contains("SEP.23.BOOSTER.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("SEP.23.BOOSTER.CLUSTER").
        set ECset to true.
    }
    if part:name:contains("SEP.25.BOOSTER.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("SEP.25.BOOSTER.CLUSTER").
        set ECset to true.
    }
    if part:name:contains("SEP.26.BOOSTER.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("SEP.26.BOOSTER.CLUSTER").
        set ECset to true.
        set Block3Cluster to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERCLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("FNB.BL1.BOOSTERCLUSTER").
        set ClusterSet to true.
        set ECset to true.
        set Block3Cluster to true.
    }
    if part:name:contains("FNB.R3.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("FNB.R3.CLUSTER").
        set ECset to true.
        set Block3Cluster to true.
    }
    if part:name:contains("SEP.23.BOOSTER.GRIDFIN") and not GFset {
        set GridfinsType to "23".
        set GridfinLength to ship:partsnamed("SEP.23.BOOSTER.GRIDFIN"):length.
        set GridfinsName to "SEP.23.BOOSTER.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("SEP.25.BOOSTER.GRIDFIN") and not GFset {
        set GridfinsType to "25".
        set GridfinLength to ship:partsnamed("SEP.25.BOOSTER.GRIDFIN"):length.
        set GridfinsName to "SEP.25.BOOSTER.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("SEP.26.BOOSTER.GRIDFIN") and not GFset {
        set GridfinsType to "26".
        set GridfinLength to ship:partsnamed("SEP.26.BOOSTER.GRIDFIN"):length.
        set GridfinsName to "SEP.26.BOOSTER.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("FNB.BL3.BOOSTERFIN") and not GFset {
        set GridfinsType to "Block3".
        set GridfinLength to ship:partsnamed("FNB.BL3.BOOSTERFIN"):length.
        set GridfinsName to "FNB.BL3.BOOSTERFIN".
        set GFset to true.
    }
    if part:name:contains("FNB.BL3.GRIDFIN") and not GFset {
        set GridfinsType to "Block3".
        set GridfinLength to ship:partsnamed("FNB.BL3.GRIDFIN"):length.
        set GridfinsName to "FNB.BL3.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERGRIDFIN") and not GFset {
        set GridfinsType to "Block1".
        set GridfinLength to ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length.
        set GridfinsName to "FNB.BL1.BOOSTERGRIDFIN".
        set GFset to true.
    }
    if part:name:contains("SEP.23.BOOSTER.HSR") and not HSset {
        set HSRType to "Block0".
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("SEP.25.BOOSTER.HSR") and not HSset {
        set HSRType to "Block1/2".
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("VS.25.HSR.BL3") and not HSset {
        set HSRType to "Block3".
        set Bl3LndProf to true.
        set HSR to part.
        set HSset to true.
    }
    if (part:name:contains("FNB.BL3.BOOSTERIHSR") or part:name:contains("FNB.BL3.IHSR")) and not HSset {
        set HSRType to "Block3".
        set Bl3LndProf to true.
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERHSR") and not HSset {
        set HSRType to "Block1/2".
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("FNB") and part:name:contains("BOOSTER") {
        set FNBBooster to true.
    }
}

if defined HSR set HSRpartname to HSR:name.
else set HSRpartname to "keinHSRmontiert".

print GridfinLength.

if GridfinLength = 4 {
    set Gridfins to list("","","","").
    for fin in ship:partsnamed(GridfinsName) {
        if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) < 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) < 90 {
            set Gridfins[0] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) > 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) < 90 {
            set Gridfins[1] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) > 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) > 90 {
            set Gridfins[2] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) < 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) > 90 {
            set Gridfins[3] to fin.
        }
    }
}
else if GridfinLength = 3 {
    set Gridfins to list("","","").
    for fin in ship:partsnamed(GridfinsName) {
        if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), -facing:topvector) < 60 {
            set Gridfins[0] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) < 60 {
            set Gridfins[1] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), -facing:starvector) < 60 {
            set Gridfins[2] to fin.
        }
    } 
}
else set Gridfins to list("","").
set x to 0.
set missingFin to list().
set foundFin to list().
set FinIDs to list().
set AllFINIDs to list().
set foundFinPart to list().
set done to false.
for fins in ship:partsnamed(GridfinsName) {
    AllFINIDs:add(fins:uid).
}
for fin in Gridfins {
    if fin = "" {
        missingFin:add(x).
    } else {
        FinIDs:add(fin:uid).
    }
    set x to x+1.
}
when x = GridfinLength then set done to true.
wait until done.
if missingFin:length > 0 {
    for id in AllFINIDs {
        if FinIDs:contains(id) {}
        else {
            foundFin:add(id).
        }
    }
}
from {local m is 0.} until m=foundFin:length STEP {set m to m+1.} DO {
    for Finpart in ship:parts {
        if Finpart:uid = foundFin[m] foundFinPart:add(Finpart).
    }
}
from {local o is 0.} until o=foundFin:length STEP {set o to o+1.} DO {
    for n in missingFin {
        set Gridfins[n] to foundFinPart[o].
    }
}
print Gridfins.
wait 0.2.

set ShipTypeFound to false.
for part in ship:parts {
    if part:name:contains("SEP.23.SHIP.BODY") or part:name:contains("SEP.23.SHIP.DEPOT") or part:name:contains("SEP.24.SHIP.CORE") or part:name:contains("SEP.25.SHIP.CORE") or part:name:contains("SEP.26.SHIP.CORE") or part:name:contains("FNB.BL2.LOX") or part:name:contains("FNB.BL3.LOX") {
        set ShipTank to part.
        set ShipConnectedToBooster to true.
        set ShipTank:getmodule("kOSProcessor"):volume:name to "Starship".
    }
    if part:name:contains("OLM.B2") {
        set PadB to true.
    }
    if part:name:contains("VS.25.BL2") {
        set RandomFlip to false.
        set ShipType to "Block2".
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.24.SHIP.FWD.RIGHT.FLAP") {
        set ShipType to "Block1".
        set RandomFlip to true.
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.23.SHIP.FWD.RIGHT") {
        set ShipType to "Block0".
        set RandomFlip to true.
        set ShipTypeFound to true.
    }
    else if part:name:contains("FNB.BL2.LOX") {
        set RandomFlip to false.
        set ShipType to "Block2".
        set ShipTypeFound to true.
    }
    else if part:name:contains("FNB.BL3.LOX") {
        set RandomFlip to false.
        set ShipType to "Block3".
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.25.SHIP.CORE") {
        set RandomFlip to false.
        set ShipType to "Block2".
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.26.SHIP.CORE") {
        set RandomFlip to false.
        set ShipType to "Block3".
        set ShipTypeFound to true.
    }
    else if not ShipTypeFound set ShipType to "None".
}

set EnginesFound to false.
FindEngines().

function FindEngines {
    set findingEngines to true.
    if BoosterEngines[0]:children:length > 1 and ( BoosterEngines[0]:children[0]:name:contains("SEP.24.R1C") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RB") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[0]:name:contains("Raptor.3RB") 
            or BoosterEngines[0]:children[0]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.B") 
            or BoosterEngines[0]:children[1]:name:contains("SEP.24.R1C") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RB")
            or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.B")
            or BoosterEngines[0]:children[1]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[1]:name:contains("FNB.R3.BOOSTER") or BoosterEngines[0]:children[0]:title:contains("Nagata") ) {
        set BoosterSingleEngines to true.
        set BoosterSingleEnginesRB to list().
        set BoosterSingleEnginesRC to list().
        set MissingList to list().
        set x to 1.
        until x > 33 {
            if ship:partstagged(x:tostring):length > 0 {
                if x < 14 BoosterSingleEnginesRC:insert(x-1,ship:partstagged(x:tostring)[0]).
                else BoosterSingleEnginesRB:insert(x-14,ship:partstagged(x:tostring)[0]).
            }
            else {
                if x < 14 BoosterSingleEnginesRC:insert(x-1, False). 
                else BoosterSingleEnginesRB:insert(x-14, False).
                MissingList:add(x).
            }
            print x.
            set x to x + 1.
        }
        if MissingList:length > 0 {
            print("The Booster is missing " + MissingList:length + " Engines!").
            if MissingList:length > 0 print MissingList.
        }
    } 
    else {
        print "No Single Engines Found".
        print BoosterEngines[0]:children:length.
        if BoosterEngines[0]:children:length > 1 print ( BoosterEngines[0]:children[0]:name:contains("SEP.24.R1C") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RB") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.B") 
            or BoosterEngines[0]:children[0]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[0]:name:contains("FNB.R3.BOOSTER") 
            or BoosterEngines[0]:children[1]:name:contains("SEP.24.R1C") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RB")
            or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.B")
            or BoosterEngines[0]:children[1]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[1]:name:contains("FNB.R3.BOOSTER") ).
        set BoosterSingleEngines to false.
    }
    set findingEngines to false.
    set EnginesFound to true.
}


set ModulesFound to false.
when EnginesFound then {
    if not BoosterSingleEngines {
        set x to 0.
        until x > BoosterEngines[0]:modules:length - 1 {
            set GimbMod to BoosterEngines[0]:getmodulebyindex(x).
            if GimbMod:name = "ModuleGimbal" {
                if GimbMod:gethiddenfield("gimbaltransformname") = "GimbalCore" or GimbMod:gethiddenfield("gimbaltransformname") = "Core" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal_Center_Three" or GimbMod:gethiddenfield("gimbaltransformname") = "GimbalCenter"
                    set CtrGimbMod to GimbMod.
                else if GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal2Inner" or GimbMod:gethiddenfield("gimbaltransformname") = "2Inner" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal2" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal_Middle_Two"
                    set Mid2GimbMod to GimbMod.
                else if GimbMod:gethiddenfield("gimbaltransformname") = "GimbalInner" or GimbMod:gethiddenfield("gimbaltransformname") = "Inner" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal_Middle_Eight"
                    set MidGimbMod to GimbMod.
            }
            set x to x + 1.
        }
    }
    if defined CtrGimbMod {} else set CtrGimbMod to false.
    if defined Mid2GimbMod {} else set Mid2GimbMod to false.
    if defined MidGimbMod {} else set MidGimbMod to false.
}

wait until EnginesFound.
set InitialError to -9999.
set maxDecel to 0.00001.
set landingRatio to 0.
set BoostBackComplete to false.
set lastVesselChange to time:seconds.
set LandingBurnStarted to false.
set BoosterHeight to 0.
set stopTime9 to 0.
set TimeStabilized to 0.
set LFBooster to 0.
set LFBoosterCap to 0.
set LiftingPointToGridFinDist to 0.
set MiddleEnginesShutdown to false.
set StarshipExists to false.
set TowerExists to false.
set TargetOLM to false.
set BoosterDocked to false.
set QuickSaveLoaded to false.
set ShipNotFound to false.
set RollAngle to 0.
set missionTimer to 0.
set BoosterRot to 0.
if BoosterCore:hasmodule("FARPartModule") {
    set FAR to true.
}
else {
    set FAR to false.
}
set FailureMessage to false.
set hover to false.

set RSS to false.
set KSRSS to false.
set STOCK to false.
set Rescale to false.
set Planet1G to CONSTANT():G * (ship:body:mass / (ship:body:radius * ship:body:radius)).
set Block1 to false.
set Block1HSR to false.
set VentCutOff to false.
set command to "".
set parameter1 to "".
set GF to false.
set GFnoGO to false.
set GE to false.
set GG to false.
set GT to false.
set GTn to false.
set GD to true.
set GfC to false.
set FC to false.
set EC to false.
set PollTimer to 999.
set HSRJet to false.
set flipStartTime to -2.
set cAbort to false.
set oldArms to false.
list targets in shiplist.
set BoosterLanded to false.
set Tminus to false.
set Rotating to false.
set WobblyBooster to false.
set TowerRotationVector to -vCrs(north:vector,up:vector).
set RollVector to vCrs(north:vector,up:vector).
set PositionError to RollVector.
set varR to 0.
set varPredct to 0.
set angle to 75.
set speed to 10.
set HighIncl to false.
set landDistance to 500.
set angleToTarget to 0.
set LandingVector to up:vector.
set TheTowerHeadingVector to vCrs(up:vector, north:vector).
set SteeringUpdateTime to 0.
set FlipTime to 0.
set CounterEngine to false.
set LandingBurnEC to false.
set Idle to true.
set offshoreDivert to false.
set AllSet to false.
set AllOnce to false.
set fullAuto to false.
set LZchange to false.
set BoosterStaticFireRunning to false.
set TMinusCountdown to 17.
set rebooted to false.
set downToThree to false.
set MidShutdownSpeed to 69.

if TFinstalled {
    set BBIgn to 100.
    set LBIgnC to 100.
    set LBIgnM to 100.
    set ifIgn to 0.
}
else {
    set BBIgn to 98.
    set LBIgnC to 98.
    set LBIgnM to 98.
    set ifIgn to 0.1.
}
local bTelemetry is GUI(150).
    set bTelemetry:style:bg to "starship_img/telemetry_bg".
    set bTelemetry:skin:label:textcolor to white.
    set bTelemetry:skin:textfield:textcolor to white.
    set bTelemetry:skin:label:font to "Arial Bold".
    set bTelemetry:skin:textfield:font to "Arial Bold".
local bAttitudeTelemetry is bTelemetry:addhlayout().
local GDlamp is bAttitudeTelemetry:addlabel().
    set GDlamp:style:bg to "starship_img/telemetry_fuel".
local boosterCluster is bAttitudeTelemetry:addvlayout().
local boosterStatus is bAttitudeTelemetry:addvlayout().
local boosterAttitude is bAttitudeTelemetry:addvlayout().
local missionTimeDisplay is bAttitudeTelemetry:addvlayout().
local shipSpace is bAttitudeTelemetry:addvlayout().
local EngBG is boosterCluster:addlabel(). 
    set EngBG:style:bg to "starship_img/EngPicBooster/zero".
    if BoosterType:contains("Block3") set EngBG:style:bg to "starship_img/EngPicBooster3/zero".
local Eng1 is boosterCluster:addlabel().
local Eng2 is boosterCluster:addlabel().
local Eng3 is boosterCluster:addlabel().
local Eng4 is boosterCluster:addlabel().
local Eng5 is boosterCluster:addlabel().
local Eng6 is boosterCluster:addlabel().
local Eng7 is boosterCluster:addlabel().
local Eng8 is boosterCluster:addlabel().
local Eng9 is boosterCluster:addlabel().
local Eng10 is boosterCluster:addlabel().
local Eng11 is boosterCluster:addlabel().
local Eng12 is boosterCluster:addlabel().
local Eng13 is boosterCluster:addlabel().
local Eng14 is boosterCluster:addlabel().
local Eng15 is boosterCluster:addlabel().
local Eng16 is boosterCluster:addlabel().
local Eng17 is boosterCluster:addlabel().
local Eng18 is boosterCluster:addlabel().
local Eng19 is boosterCluster:addlabel().
local Eng20 is boosterCluster:addlabel().
local Eng21 is boosterCluster:addlabel().
local Eng22 is boosterCluster:addlabel().
local Eng23 is boosterCluster:addlabel().
local Eng24 is boosterCluster:addlabel().
local Eng25 is boosterCluster:addlabel().
local Eng26 is boosterCluster:addlabel().
local Eng27 is boosterCluster:addlabel().
local Eng28 is boosterCluster:addlabel().
local Eng29 is boosterCluster:addlabel().
local Eng30 is boosterCluster:addlabel().
local Eng31 is boosterCluster:addlabel().
local Eng32 is boosterCluster:addlabel().
local Eng33 is boosterCluster:addlabel().
set EngClusterDisplay to List(Eng1, Eng2, Eng3, Eng4, Eng5, Eng6, Eng7, Eng8, Eng9, Eng10, Eng11, Eng12, Eng13, 
            Eng14, Eng15, Eng16, Eng17, Eng18, Eng19, Eng20, Eng21, Eng22, Eng23, Eng24, Eng25, Eng26, Eng27, Eng28, Eng29, Eng30, Eng31, Eng32, Eng33).
for lbl in EngClusterDisplay {
    set lbl:style:bg to "starship_img/EngPicBooster/0".
}
local bSpeed is boosterStatus:addlabel("<b>SPEED  </b>").
    set bSpeed:style:wordwrap to false.
local bAltitude is boosterStatus:addlabel("<b>ALTITUDE  </b>").
    set bAltitude:style:wordwrap to false.

local bLOX is boosterStatus:addhlayout().
local bLOXLabel is bLOX:addlabel("<b>LOX  </b>").
    set bLOXLabel:style:wordwrap to false.
local bLOXBorder is bLOX:addlabel("").
    set bLOXBorder:style:align to "CENTER".
    set bLOXBorder:style:bg to "starship_img/telemetry_fuel_bg".
local bLOXSlider is bLOX:addlabel().
    set bLOXSlider:style:align to "CENTER".
    set bLOXSlider:style:bg to "starship_img/telemetry_fuel".
local bLOXNumber is bLOX:addlabel("100%").
    set bLOXNumber:style:wordwrap to false.
    set bLOXNumber:style:align to "LEFT".

local bCH4 is boosterStatus:addhlayout().
local bCH4Label is bCH4:addlabel("<b>CH4  </b>").
    set bCH4Label:style:wordwrap to false.
local bCH4Border is bCH4:addlabel("").
    set bCH4Border:style:align to "CENTER".
    set bCH4Border:style:bg to "starship_img/telemetry_fuel_bg".
local bCH4Slider is bCH4:addlabel().
    set bCH4Slider:style:align to "CENTER".
    set bCH4Slider:style:bg to "starship_img/telemetry_fuel".
local bCH4Number is bCH4:addlabel("100%").
    set bCH4Number:style:wordwrap to false.
    set bCH4Number:style:align to "LEFT".

local bThrust is boosterStatus:addlabel("<b>THRUST  </b>").
local bAttitude is boosterAttitude:addlabel().
    set bAttitude:style:bg to "starship_img/booster/0".
local missionTimeLabel is missionTimeDisplay:addlabel().
local ClockHeader is missionTimeDisplay:addlabel().
    set ClockHeader:style:align to "center".
    set ClockHeader:text to MissionName.

local VersionDisplay is GUI(100).
    local VersionDisplayLabel is VersionDisplay:addlabel().
        set VersionDisplayLabel:style:align to "center".
        set VersionDisplayLabel:text to Scriptversion.
VersionDisplay:show().
local shipBackground is shipSpace:addlabel().



set bTelemetry:draggable to false.


local bGUI is GUI(150).
    set bGUI:style:bg to "starship_img/telemetry_bg".
    set bGUI:style:padding:v to 0.
    set bGUI:style:padding:h to 0.
    set bGUI:x to 0.
    set bGUI:skin:button:bg to  "starship_img/telemetry_bg".
    set bGUI:skin:button:on:bg to  "starship_img/starship_background_light".
    set bGUI:skin:button:hover:bg to  "starship_img/starship_background_light".
    set bGUI:skin:button:hover_on:bg to  "starship_img/starship_background_light".
    set bGUI:skin:button:textcolor to white.
    set bGUI:skin:label:textcolor to white.
    set bGUI:skin:textfield:textcolor to white.

local bGUIBox is bGUI:addhlayout().

local PollGUI is bGUIBox:addvlayout().
    
local leftright is PollGUI:addhlayout().
local GoNoGoPoll is leftright:addvlayout().
    set GoNoGoPoll:style:bg to "starship_img/starship_background_dark".
local Space is leftright:addvlayout().
local FDDecision is leftright:addvlayout().
local Space2 is leftright:addvlayout().

local spaceLabel is Space:addlabel("").
local spaceLabel2 is Space2:addlabel("").

local data1 is GoNoGoPoll:addlabel("Tower: ").
    set data1:style:wordwrap to false.
local Vehicle1 is GoNoGoPoll:addhlayout().
local data2 is Vehicle1:addlabel("Engines: ").
    set data2:style:wordwrap to false.
local data25 is Vehicle1:addlabel("Fuel: ").
    set data25:style:wordwrap to false.
local Vehicle2 is GoNoGoPoll:addhlayout().
local data3 is Vehicle2:addlabel("Gridfins: ").
    set data3:style:wordwrap to false.
local data35 is Vehicle2:addlabel("Tanks: ").
    set data35:style:wordwrap to false.
local data4 is GoNoGoPoll:addlabel("Flight Director: ").
    set data4:style:wordwrap to false.
local message0 is FDDecision:addlabel("<b>Flight Director:</b>").
    set message0:style:wordwrap to false.
local message1 is FDDecision:addlabel("<color=yellow>Go for Catch?</color>").
    set message1:style:wordwrap to false.
local buttonbox is FDDecision:addhlayout().
local Go to buttonbox:addbutton("<b><color=green>Confirm</color></b>").
    set Go:style:bg to "starship_img/starship_background_dark".
local NoGo to buttonbox:addbutton("<b><color=red>Deny</color></b>").
    set NoGo:style:bg to "starship_img/starship_background_dark".
local message4 is GoNoGoPoll:addlabel("Current decision: ").
    set message4:style:wordwrap to false.
local message3 is FDDecision:addlabel("Poll ending in: ??s").
    set message3:style:wordwrap to false.


CreateTelemetry().


function CreateTelemetry {
    
    set bGUI:style:border:h to 10*TScale.
    set bGUI:style:border:v to 10*TScale.
    set bGUI:y to -367*TScale.
    set bGUI:skin:button:border:v to 10*TScale.
    set bGUI:skin:button:border:h to 10*TScale.

    set spaceLabel:style:width to 10*TScale.
    set spaceLabel2:style:width to 8*TScale.

    set data1:style:margin:left to 10*TScale.
    set data1:style:margin:top to 10*TScale.
    set data1:style:width to 230*TScale.
    set data1:style:fontsize to 16*TScale.

    set data2:style:margin:left to 10*TScale.
    set data2:style:width to 115*TScale.
    set data2:style:fontsize to 16*TScale.

    set data25:style:margin:left to 10*TScale.
    set data25:style:width to 115*TScale.
    set data25:style:fontsize to 16*TScale.

    set data3:style:margin:left to 10*TScale.
    set data3:style:width to 115*TScale.
    set data3:style:fontsize to 16*TScale.

    set data35:style:margin:left to 10*TScale.
    set data35:style:width to 115*TScale.
    set data35:style:fontsize to 16*TScale.

    set data4:style:margin:left to 10*TScale.
    set data4:style:width to 230*TScale.
    set data4:style:fontsize to 16*TScale.

    set message0:style:margin:left to 10*TScale.
    set message0:style:margin:top to 15*TScale.
    set message0:style:width to 200*TScale.
    set message0:style:fontsize to 21*TScale.

    set message1:style:margin:left to 10*TScale.
    set message1:style:margin:top to 15*TScale.
    set message1:style:width to 200*TScale.
    set message1:style:fontsize to 21*TScale.

    set Go:style:width to 100*TScale.
    set Go:style:border:h to 10*(TScale^0.6).
    set Go:style:border:v to 10*(TScale^0.6).
    set Go:style:fontsize to 18*TScale.

    set NoGo:style:width to 100*TScale.
    set NoGo:style:border:h to 10*(TScale^0.6).
    set NoGo:style:border:v to 10*(TScale^0.6).
    set NoGo:style:fontsize to 18*TScale.

    set message4:style:margin:left to 10*TScale.
    set message4:style:margin:top to 10*TScale.
    set message4:style:width to 230*TScale.
    set message4:style:fontsize to 16*TScale.

    set message3:style:margin:left to 10*TScale.
    set message3:style:margin:top to 5*TScale.
    set message3:style:width to 200*TScale.
    set message3:style:fontsize to 18*TScale.

//--------------

    set bTelemetry:style:border:h to 10*TScale.
    set bTelemetry:style:border:v to 10*TScale.
    set bTelemetry:style:padding:v to 0.
    set bTelemetry:style:padding:h to 0.
    set bTelemetry:x to 0.
    set bTelemetry:y to -200*TScale.
    
    set GDlamp:style:margin:top to 170*TScale.
    set GDlamp:style:margin:left to 0.
    set GDlamp:style:width to 0.
    set GDlamp:style:height to 0.
    set GDlamp:style:overflow:left to -10*TScale.
    set GDlamp:style:overflow:right to 20*TScale.
    set GDlamp:style:overflow:top to 0*TScale.
    set GDlamp:style:overflow:bottom to -25*TScale.

    set overflow to 0.
    set EngBG:style:width to floor(180*TScale).
    set EngBG:style:height to floor(180*TScale).
    set EngBG:style:margin:top to ceiling(12*TScale).
    set EngBG:style:margin:left to 19*TScale.
    set EngBG:style:margin:right to ceiling(20*TScale).
    set EngBG:style:overflow:top to overflow.
    set EngBG:style:overflow:bottom to -overflow.
    set overflow to overflow + floor(192*TScale).
    for engLbl in EngClusterDisplay {
        set engLbl:style:width to floor(180*TScale).
        set engLbl:style:height to floor(180*TScale).
        set engLbl:style:margin:top to ceiling(12*TScale).
        set engLbl:style:margin:left to 19*TScale.
        set engLbl:style:margin:right to ceiling(20*TScale).
        set engLbl:style:overflow:top to overflow.
        set engLbl:style:overflow:bottom to -overflow.
        set overflow to overflow + floor(192*TScale).
    }

    set bSpeed:style:margin:left to 10*TScale.
    set bSpeed:style:margin:top to 14*TScale.
    set bSpeed:style:width to 296*TScale.
    set bSpeed:style:fontsize to 28*TScale.

    set bAltitude:style:margin:left to 10*TScale.
    set bAltitude:style:margin:top to 2*TScale.
    set bAltitude:style:width to 296*TScale.
    set bAltitude:style:fontsize to 28*TScale.

    set bLOXLabel:style:margin:left to 15*TScale.
    set bLOXLabel:style:margin:top to 10*TScale.
    set bLOXLabel:style:width to 60*TScale.
    set bLOXLabel:style:fontsize to 18*TScale.

    set bLOXBorder:style:margin:left to 0*TScale.
    set bLOXBorder:style:margin:top to 18*TScale.
    set bLOXBorder:style:width to 190*TScale.
    set bLOXBorder:style:height to 8*TScale.
    set bLOXBorder:style:border:h to 4*(TScale^0.6).
    set bLOXBorder:style:border:v to 0*TScale.
    set bLOXBorder:style:overflow:left to 0*TScale.
    set bLOXBorder:style:overflow:right to 8*TScale.
    set bLOXBorder:style:overflow:bottom to 1*TScale.

    set bLOXSlider:style:margin:left to 0*TScale.
    set bLOXSlider:style:margin:top to 18*TScale.
    set bLOXSlider:style:width to 0*TScale.
    set bLOXSlider:style:height to 8*TScale.
    set bLOXSlider:style:border:h to 4*(TScale^0.6).
    set bLOXSlider:style:border:v to 0*TScale.
    set bLOXSlider:style:overflow:left to 200*TScale.
    set bLOXSlider:style:overflow:right to 0*TScale.
    set bLOXSlider:style:overflow:bottom to 1*TScale.

    set bLOXNumber:style:padding:left to 0*TScale.
    set bLOXNumber:style:margin:left to 10*TScale.
    set bLOXNumber:style:margin:top to 12*TScale.
    set bLOXNumber:style:width to 20*TScale.
    set bLOXNumber:style:fontsize to 12*TScale.
    set bLOXNumber:style:overflow:left to 80*TScale.
    set bLOXNumber:style:overflow:right to 0*TScale.
    set bLOXNumber:style:overflow:bottom to 0*TScale.

    set bCH4Label:style:margin:left to 15*TScale.
    set bCH4Label:style:margin:top to 4*TScale.
    set bCH4Label:style:width to 60*TScale.
    set bCH4Label:style:fontsize to 18*TScale.

    set bCH4Border:style:margin:left to 0*TScale.
    set bCH4Border:style:margin:top to 13*TScale.
    set bCH4Border:style:width to 190*TScale.
    set bCH4Border:style:height to 8*TScale.
    set bCH4Border:style:border:h to 4*(TScale^0.6).
    set bCH4Border:style:border:v to 0*TScale.
    set bCH4Border:style:overflow:left to 0*TScale.
    set bCH4Border:style:overflow:right to 8*TScale.
    set bCH4Border:style:overflow:bottom to 1*TScale.

    set bCH4Slider:style:margin:left to 0*TScale.
    set bCH4Slider:style:margin:top to 13*TScale.
    set bCH4Slider:style:width to 0*TScale.
    set bCH4Slider:style:height to 8*TScale.
    set bCH4Slider:style:border:h to 4*(TScale^0.6).
    set bCH4Slider:style:border:v to 0*TScale.
    set bCH4Slider:style:overflow:left to 200*TScale.
    set bCH4Slider:style:overflow:right to 0*TScale.
    set bCH4Slider:style:overflow:bottom to 1*TScale.

    set bCH4Number:style:padding:left to 0*TScale.
    set bCH4Number:style:margin:left to 10*TScale.
    set bCH4Number:style:margin:top to 7*TScale.
    set bCH4Number:style:width to 20*TScale.
    set bCH4Number:style:fontsize to 12*TScale.
    set bCH4Number:style:overflow:left to 80*TScale.
    set bCH4Number:style:overflow:right to 0*TScale.
    set bCH4Number:style:overflow:bottom to 0*TScale.

     set bThrust:style:wordwrap to false.
     set bThrust:style:margin:left to 10*TScale.
     set bThrust:style:margin:top to 10*TScale.
     set bThrust:style:width to 150*TScale.
     set bThrust:style:fontsize to 14*TScale.

    set bAttitude:style:margin:left to 20*TScale.
    set bAttitude:style:margin:right to 20*TScale.
    set bAttitude:style:width to 170*TScale.
    set bAttitude:style:height to 170*TScale.
    set bAttitude:style:margin:top to 12*TScale.

    set missionTimeLabel:style:wordwrap to false.
    set missionTimeLabel:style:margin:left to 130*TScale.
    set missionTimeLabel:style:margin:right to 160*TScale.
    set missionTimeLabel:style:margin:top to 70*TScale.
    set missionTimeLabel:style:width to 160*TScale.
    set missionTimeLabel:style:fontsize to 42*TScale.
    set missionTimeLabel:style:align to "center".

    set ClockHeader:style:wordwrap to false.
    set ClockHeader:style:margin:left to 130*TScale.
    set ClockHeader:style:margin:right to 160*TScale.
    set ClockHeader:style:margin:top to 10*TScale.
    set ClockHeader:style:width to 160*TScale.
    set ClockHeader:style:fontsize to 24*TScale.

    set VersionDisplay:x to 0.
    set VersionDisplay:y to 25*TScale.
    set VersionDisplay:style:bg to "".
        set VersionDisplayLabel:style:wordwrap to false.
        set VersionDisplayLabel:style:width to 100*TScale.
        set VersionDisplayLabel:style:fontsize to 12*TScale.

    set shipBackground:style:width to 944*TScale.
}


set Go:onclick to {
    set GD to true.
}.
set NoGo:onclick to {
    set GD to false.
}.

if bodyexists("Earth") {
    if body("Earth"):radius > 1600000 {
        set RSS to true.
        set Planet to "Earth".
        set LaunchSites to lexicon("KSC", "28.549072,-80.655925").
        set offshoreSite to latlng(28.549,-80.5).
        set BoosterHeight to 70.6.
        set LiftingPointToGridFinDist to 4.5.
        set LFBoosterFuelCutOff to 10000.
        if FAR {
            set LngCtrlPID to PIDLOOP(0.36, 0.45, 0.3, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.36, 0.3, 0.3, -10, 10).
        }
        set BoosterGlideDistance to 2800. //2400 
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.07.
        if BoosterType:contains("Block3") set BoosterGlideDistance to 3000.
        set BoosterGlideFactor to 1.15.
        set VelCancelFactor to 1.
        set LngCtrlPID:setpoint to 20. //24
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.15, -5, 5).
        set RollVector to heading(270,0):vector.
        set BoosterReturnMass to 200.
        set BoosterRaptorThrust to 2220.
        set BoosterRaptorThrust3 to 2230.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 2500.
            set BoosterRaptorThrust3 to 2510.
        }
        set Scale to 1.6.
        set CorrFactor to 0.4.
        set PIDFactor to 24.
        set CatchVS to -0.5.
    }
    else {
        set KSRSS to true.
        set Planet to "Earth".
        set LaunchSites to lexicon("KSC", "28.50895,-81.20396").
        set offshoreSite to latlng(28.50895,-80.4).
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LFBoosterFuelCutOff to 2600. //3000
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        set BoosterGlideDistance to 1450.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.24.
        if BoosterType:contains("Block3") set BoosterGlideDistance to 1650.
        set BoosterGlideFactor to 1.25.
        set VelCancelFactor to 0.4.
        set LngCtrlPID:setpoint to 32. //75
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.1, -5, 5).
        set RollVector to heading(242,0):vector.
        set BoosterReturnMass to 125.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 655.
            set BoosterRaptorThrust3 to 660.
        }
        set Scale to 1.
        set CorrFactor to 0.6.
        set PIDFactor to 8.
        set CatchVS to -0.4.
    }
}
else {
    if body("Kerbin"):radius > 1000000 {
        set KSRSS to true.
        set Planet to "Kerbin".
        set LaunchSites to lexicon("KSC", "28.50895,-81.20396").
        set offshoreSite to latlng(28.50895,-80.4).
        if body("Kerbin"):radius < 1500001 {
            set RESCALE to true.
            set LaunchSites to lexicon("KSC", "-0.0970,-74.5833").
            set offshoreSite to latlng(-0.09,-74.3).
        }
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LFBoosterFuelCutOff to 2600. //3000
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        set BoosterGlideDistance to 1400.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.24.
        if BoosterType:contains("Block3") set BoosterGlideDistance to 1600.
        set BoosterGlideFactor to 1.25.
        set VelCancelFactor to 0.4.
        set LngCtrlPID:setpoint to 32. //75
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.15, -5, 5).
        set RollVector to heading(242,0):vector.
        set BoosterReturnMass to 125.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 655.
            set BoosterRaptorThrust3 to 660.
        }
        set Scale to 1.
        set CorrFactor to 0.6.
        set PIDFactor to 8.
        set CatchVS to -0.4.
    }
    else {
        set STOCK to true.
        set Planet to "Kerbin".
        set LaunchSites to lexicon("KSC", "-0.0972,-74.5577", "Dessert", "-6.5604,-143.95", "Woomerang", "45.2896,136.11", "Baikerbanur", "20.6635,-146.4210").
        set offshoreSite to latlng(-0.097,-73).
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LFBoosterFuelCutOff to 2950.
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.28, 0.36, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.28, 0.36, -10, 10).
        }
        set BoosterGlideDistance to 1600. //1100
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.2.
        if BoosterType:contains("Block3") set BoosterGlideDistance to 1400.
        set BoosterGlideFactor to 1.15.
        set VelCancelFactor to 0.3.
        set LngCtrlPID:setpoint to 50. //50
        set LatCtrlPID to PIDLOOP(0.25, 0.15, 0.15, -5, 5).
        set RollVector to heading(270,0):vector.
        set BoosterReturnMass to 125.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 655.
            set BoosterRaptorThrust3 to 660.
        }
        set Scale to 1.
        set CorrFactor to 0.54.
        set PIDFactor to 8.
        set CatchVS to -0.5.
    }
}

for res in bCH4Tank:resources {
    if res:name = "LqdMethane" {
        set LFBoosterFuelCutOff to LFBoosterFuelCutOff * 5.310536.
    }
}

set v2 to up:vector.
set t2 to 0.
set DragDecel to 0.
set maxAoA to 12.
set OldCorrFactor to CorrFactor.

if BoosterSingleEngines set LFBoosterFuelCutOff to LFBoosterFuelCutOff * 1.2.

if BoosterType:contains("Block3") {
    set LFBoosterFuelCutOff to LFBoosterFuelCutOff * Scale.
    set BoosterHeight to 45.4*Scale.
    set maxAoA to 16.
    set Block3PollTime to 20.
    set BoosterGlideFactor to BoosterGlideFactor * 0.85.
} else 
    set Block3PollTime to 0.
if FNBBooster {
    set BoosterGlideFactor to BoosterGlideFactor * 0.85.
} 
if FNBBooster and not BoosterType:contains("Block3") {
    set LFBoosterFuelCutOff to LFBoosterFuelCutOff * 0.9.
    set BoosterGlideDistance to BoosterGlideDistance * 1.25.
}

set RadarAltOffset to BoosterHeight.
lock RadarAlt to alt:radar - RadarAltOffset.
lock GSVec to vxcl(up:vector,velocity:surface).
set LandingBurnAlt to 1800.
set maxRoll to 5.

set BoosterDockingHeight to 29.8*Scale.
set maxstabengage to 80 * Scale.
set maxpusherengage to 0.33*Scale.

set MZHeight to 70*Scale.

set BoosterDockingHeight to 32.6*Scale.
if RSS set BoosterDockingHeight to BoosterDockingHeight + 0.65.
set maxstabengage to 100 * Scale.
set maxpusherengage to 0.3*Scale.

if BoosterSingleEngines set IgnitionTime to 0.8.
else set IgnitionTime to 0.75.

if not ship:status = "FLYING" and not ship:status = "SUB_ORBITAL" or ship:status = "PRELAUNCH" set landingzone to ship:geoposition.
else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 and addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 and addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 and addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else if addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else set landingzone to ship:geoposition.

set TgtLandingzone to landingzone.


SetGridFinAuthority(36).
DeactivateGridFins().

if exists("0:/BoosterFlightData.csv") {
    deletepath("0:/BoosterFlightData.csv").
}



//catchVarIni
set cgThrFloorA     to 0.9/Scale^1.1.
if Bl3LndProf set cgThrLow    to 0.85.
else set cgThrLow   to 0.9.
if Bl3LndProf set cgThrB      to 0.9 - Scale/10.
else set cgThrB     to 0.9.
set cgBrakeK        to 0.92.
set cgThrRate       to 0.75.
set cgSlew          to 6.
set cgThrMin        to 0.33.
set cgPhaseDrop     to 0.6.
set cgRetroUp       to 0.14.
set cgRetroDev      to 5.
set cgCorrGainA     to 0.3.
set cgGateDecel     to 24.
set cgTgoMin        to 2.
set cgLead          to 1.24.
set cgTauVz         to 1.2/Scale^0.3.
set cgTauVhCalm     to 4. 
set cgTauVhUrgent   to 1.6.
set cgDLin          to 1*Scale.
set cgDzHold        to 0.5*Scale.
set cgDistTau       to 0.7.
set cgDistGain      to 0.7.
set cgTiltMax       to 32.
set cgTiltMin       to 20.
set cgEndHeight     to 4*Scale.
set cgHBrakeFrac    to 0.75.
set cgHLead         to 1.4.
set cgLeadV         to 0.3.
set cgHLatchFrac to 0.7.
if Bl3LndProf set cgVGateDes  to 124 * Scale^0.5.
else set cgVGateDes to 69 * (Scale*0.65 - 0.04).
set cgDistGainH     to 0.15.
set cgActive        to false.
set cgTgo           to 0.
set cgPhase         to "A".
set cgIgnExtra      to 0.6.
set cgV3            to 6.
set cgThrReqIgn     to 0.
set cgHG            to 0.
set cgTauVh         to 2.
set cgLastThrot     to 0.5.
set cgGateFixed     to false.
set cgBraking       to false.

// catch log (written whenever there is a KSC connection, like the other logs; new file at every program run)
set cgLogFile       to "0:/BoosterCatchLog.csv".
set cgLogPeriod     to 0.2.     // [s]   row interval
set cgLogLast       to 0.
set cgLogT0         to -1.
set cgLogValues     to lexicon().
set cgLogKeys       to list(
    "phase","alt","radar","hArms","dz","vzPred","vzAct","S","tgo",
    "x","y","vx","vy","xPred","yPred","vxPred","vyPred","xLz","yLz",
    "aMax","thrRaw","thr","aCmdX","aCmdY","aCmdZ","aThrX","aThrY","aThrZ",
    "cmdTiltX","cmdTiltY","fwdTiltX","fwdTiltY","slewCut","angErr","rollErr",
    "distX","distY","distZ","dragComp",
    "A_hG","A_dzA","A_aPath","A_aMag","A_floor","A_tau","A_aHKX","A_aHKY","A_aCorrX","A_aCorrY","A_devBase","A_entryX","A_entryY",
    "B_aReq","B_aDes","B_aZnet","B_brake","B_term","B_tauH","B_tauVh",
    "B_D","B_vc","B_vPer","B_aNeed","B_aHf","B_hLatch","B_branch","B_vCr","B_vLatch","B_aAlong",
    "B_aHDemX","B_aHDemY","B_hMax","B_tiltLim","B_clamp").
set cgLogPhaseSeen  to "".
set cgLogMidSeen    to false.
set cgLogBrakeSeen  to false.
set cgLogHLatchSeen to false.
set cgLogTermSeen   to false.
set cgLogAbortSeen  to false.
set cgLogLzLat      to 0.
set cgLogLzLng      to 0.

function cgLogOk { return homeconnection:isconnected. }

function cgLogAxes {      // [along, side]: along = -cgH (toward the tower = direction of a front approach), side = up x along
    local upV is up:vector.
    local axisAlong is v(0,0,0).
    if (defined cgH) set axisAlong to vxcl(upV, -cgH).
    if axisAlong:mag < 0.01 set axisAlong to vxcl(upV, -TheTowerHeadingVector).
    if axisAlong:mag < 0.01 set axisAlong to north:vector.
    set axisAlong to axisAlong:normalized.
    return list(axisAlong, vcrs(upV, axisAlong):normalized).
}

function cgLogHead {      // once per program run: settings line + column names
    if cgLogT0 < 0 {
        set cgLogT0 to time:seconds.
        if exists(cgLogFile) deletepath(cgLogFile).
        local towerHeadingDeg is 0.
        if (defined cgH) set towerHeadingDeg to round(mod(arctan2(vdot(cgH, vcrs(up:vector, north:vector)), vdot(cgH, north:vector)) + 360, 360), 1).
        local towerHeadingName is "-".
        if (defined TowerHeading) set towerHeadingName to TowerHeading.
        LOG ("# BoosterCatch log " + timestamp():calendar + " " + timestamp():clock + " | body " + body:name + " | Scale " + Scale + " | mass " + round(ship:mass,1) + " t | BoosterHeight " + round(BoosterHeight,1) + " | MZHeight " + round(MZHeight,1)
            + " | TargetOLM " + TargetOLM + " | PadB " + PadB + " | TowerHeading " + towerHeadingName + " (cgH " + towerHeadingDeg + " deg) | CatchVS " + CatchVS + " | Bl3LndProf " + Bl3LndProf
            + " | ThrFloorA " + round(cgThrFloorA,3) + " | ThrLow " + cgThrLow + " | ThrB " + cgThrB + " | BrakeK " + cgBrakeK + " | ThrRate " + cgThrRate + " | Slew " + cgSlew + " | ThrMin " + cgThrMin + " | PhaseDrop " + cgPhaseDrop
            + " | RetroUp " + cgRetroUp + " | RetroDev " + cgRetroDev + " | CorrGainA " + cgCorrGainA + " | GateDecel " + cgGateDecel + " | TgoMin " + cgTgoMin + " | Lead " + cgLead
            + " | TauVz " + round(cgTauVz,2) + " | TauVh " + round(cgTauVh,2) + " | TauVhCalm " + cgTauVhCalm + " | TauVhUrgent " + cgTauVhUrgent + " | DLin " + round(cgDLin,2) + " | DzHold " + round(cgDzHold,2)
            + " | DistTau " + cgDistTau + " | DistGain " + cgDistGain + " | DistGainH " + cgDistGainH + " | TiltMin " + cgTiltMin + " | TiltMax " + cgTiltMax + " | EndHeight " + round(cgEndHeight,2)
            + " | HBrakeFrac " + cgHBrakeFrac + " | HLatchFrac " + cgHLatchFrac + " | HLead " + cgHLead + " | VGateDes " + round(cgVGateDes,1) + " | VGate " + round(cgVGate,1) + " | IgnExtra " + cgIgnExtra
            + " | DE " + round(cgDE,1) + " | Offset " + round(cgOffset:mag,2)
            + " | pitchts " + steeringManager:pitchts + " | yawts " + steeringManager:yawts + " | maxstop " + steeringManager:maxstoppingtime + " | ipu " + config:ipu) to cgLogFile.
        local headerText is "t".
        for logKey in cgLogKeys set headerText to headerText + "," + logKey.
        LOG headerText to cgLogFile.
        set cgLogLzLat to landingzone:lat.  set cgLogLzLng to landingzone:lng.
    }
}

function cgLogEv {        // event line
    parameter logMessage.
    if not cgLogOk() return.
    cgLogHead().
    LOG ("# " + round(time:seconds - cgLogT0, 2) + " " + logMessage) to cgLogFile.
}

function cgLogState {     // short state text for the events (actual state, target = guidance target)
    local logAxes is cgLogAxes().
    local relTarget is vxcl(up:vector, BoosterCore:position + BoosterHeight*0.4*up:vector - (landingzone:position + cgOffset)).
    local velSurface is velocity:surface.
    return "alt " + round(altitude) + " m, radar " + round(RadarAlt, 1) + " m, hArms " + round(cgHeightAboveArms(), 1) + " m, vz " + round(verticalspeed, 2) + " m/s, vx/vy " + round(vdot(velSurface, logAxes[0]), 2) + "/" + round(vdot(velSurface, logAxes[1]), 2)
        + " m/s, x/y " + round(vdot(relTarget, logAxes[0]), 2) + "/" + round(vdot(relTarget, logAxes[1]), 2) + " m, thr " + round(throttle, 2).
}

function cgLogRow {       // one row, values collected in cgLogValues during the guidance step
    cgLogHead().
    local rowText is "" + round(time:seconds - cgLogT0, 2).
    for logKey in cgLogKeys {
        if cgLogValues:haskey(logKey) set rowText to rowText + "," + cgLogValues[logKey].
        else set rowText to rowText + ",".
    }
    LOG rowText to cgLogFile.
}

function cgLogWatch {     // events: phase changes, latches, target moves, abort
    if not cgLogOk() return.
    if cgPhase <> cgLogPhaseSeen {
        if cgLogPhaseSeen = "" cgLogEv("IGNITION / phase A: " + cgLogState() + ", aMax " + round(ship:availablethrust/max(ship:mass,0.001), 1) + " m/s², hG " + round(cgHG, 1) + " m, entry point " + round(cgDE, 1) + " m in front of the arms").
        else cgLogEv("phase " + cgLogPhaseSeen + " -> " + cgPhase + ": " + cgLogState() + ", aMax " + round(ship:availablethrust/max(ship:mass,0.001), 1) + " m/s², tgo " + round(cgTgo, 2) + " s").
        set cgLogPhaseSeen to cgPhase.
    }
    if MiddleEnginesShutdown and not cgLogMidSeen { set cgLogMidSeen to true. cgLogEv("middle engines shut down: " + cgLogState()). }
    if cgBraking and not cgLogBrakeSeen { set cgLogBrakeSeen to true. cgLogEv("vertical brake latched: " + cgLogState() + ", tgo " + round(cgTgo, 2) + " s"). }
    if (defined cgHBrakeL) { if cgHBrakeL and not cgLogHLatchSeen { set cgLogHLatchSeen to true. cgLogEv("horizontal brake latched: " + cgLogState() + ", tgo " + round(cgTgo, 2) + " s"). } }
    if cgTerminal and not cgLogTermSeen { set cgLogTermSeen to true. cgLogEv("vertical hold (dz <= DzHold): " + cgLogState()). }
    if abs(landingzone:lat - cgLogLzLat) > 1e-7 or abs(landingzone:lng - cgLogLzLng) > 1e-7 {
        local logAxes is cgLogAxes().
        local targetJump is vxcl(up:vector, landingzone:position - latlng(cgLogLzLat, cgLogLzLng):position).
        cgLogEv("target moved by " + round(vdot(targetJump, logAxes[0]), 2) + " m along / " + round(vdot(targetJump, logAxes[1]), 2) + " m side: " + cgLogState()).
        set cgLogLzLat to landingzone:lat.  set cgLogLzLng to landingzone:lng.
    }
    if (cAbort or LandSomewhereElse) and not cgLogAbortSeen { set cgLogAbortSeen to true. cgLogEv("abort/off-target (cAbort " + cAbort + ", LandSomewhereElse " + LandSomewhereElse + "): " + cgLogState()). }
}

//catchFuncs
function cgToSurf {
    parameter vec.
    return v(vdot(vec, up:vector), vdot(vec, north:vector), vdot(vec, vcrs(up:vector, north:vector))).
}
function cgFromSurf {
    parameter c.
    return up:vector*c:x + north:vector*c:y + vcrs(up:vector, north:vector)*c:z.
}

function cgSolveTgo {
    parameter dz, S, c.               
    if dz <= 0 return cgTgoMin.
    set S to max(S, 1).
    local D is 36*S^2 - 48*c*dz.
    if D < 0 return 4*dz/S.
    return 24*dz/(6*S + sqrt(D)).
}

function cgLimitAngle {
    parameter vec, ref, maxAng.
    if vang(vec, ref) <= maxAng return vec.
    local perp is vxcl(ref, vec).
    if perp:mag < 0.0001 return ref:normalized * vec:mag.
    return (ref:normalized*cos(maxAng) + perp:normalized*sin(maxAng)) * vec:mag.
}

function cgHeightAboveArms {
    local h is RadarAlt.
    if GfC and not LandSomewhereElse and abs((alt:radar - RadarAltOffset) - RadarAlt) < 5*Scale
        set h to h - MZHeight.
    return h.
}

function cgGateMass {
    parameter vG, gMag, aMax13. 
    local isp is 350.           
    if BoosterSingleEngines {if BoosterSingleEnginesRC[0]:hassuffix("slisp")
        set isp to max(200, BoosterSingleEnginesRC[0]:slisp).}
    else set isp to max(200, BoosterEngines[0]:slisp).
    local spd  is velocity:surface:mag.
    local vRms is sqrt((spd^2 + spd*vG + vG^2)/3).
    local dAvg is (vRms^2/9000) * min(1, 305/max(vRms,1)).
    local cosT is (max(0.2, vdot(-velocity:surface:normalized, up:vector)) + 1)/2.
    local dvB  is max(0, spd - vG).
    local tA   is dvB / max(1, cgThrFloorA*aMax13 - gMag).
    local dv   is max(0, dvB + (gMag*cosT - dAvg)*tA).
    return ship:mass * constant:e^(-dv/(isp*9.80665)).
}

function cgGateHeight {
    parameter vG, gMag, aMax13.
    local mG is cgGateMass(vG, gMag, aMax13).
    local a3 is max(0.5, cgThrLow*(3*BoosterRaptorThrust3/mG) - gMag).
    local a5 is max(0.5, cgThrLow*(5*BoosterRaptorThrust3/mG) - gMag).
    local vT2 is CatchVS^2.
    if Bl3LndProf {
        local v3 is min(cgV3, vG).
        return (vG^2 - v3^2)/(2*a5) + (v3^2 - vT2)/(2*a3) + cgEndHeight.
    }
    return (vG^2 - vT2)/(2*a3) + cgEndHeight.
}

function CatchIgnitionCheck {
    if not (defined maxDecel3) return false.
    local upV  is up:vector.
    local gMag is body:mu / body:position:sqrmagnitude.
    local vel  is velocity:surface.
    local tI   is IgnitionTime + cgIgnExtra.

    local aCoast is -upV*gMag - vel:normalized*DragDecel.
    local velP is vel + aCoast*tI.
    local dz   is cgHeightAboveArms() - cgEndHeight + vdot(vel, upV)*tI + 0.5*vdot(aCoast, upV)*tI^2.

    local vG   is cgVGateDes.
    set cgHG to cgGateHeight(vG, gMag, maxDecel + 9.805).

    if vdot(velP, upV) >= 0 or velP:mag <= vG { set cgThrReqIgn to 0. return false. }

    local cosT is max(0.2, vdot(-velP:normalized, upV)).
    local s    is (dz - (cgHG - cgEndHeight))/cosT.
    local aMax is maxDecel + gMag.
    if s <= 1 set cgThrReqIgn to 99. 
    else set cgThrReqIgn to ((velP:mag^2 - vG^2)/(2*s) + gMag*cosT - DragDecel)/aMax.

    if cgThrReqIgn >= cgThrFloorA or RadarAlt < 1200 {
        set cgVGate to vG.
        set cgGateFixed to true.
        return true.
    }
    return false.
}

function CatchGuidanceInit {
    local aMax is ship:availablethrust / max(ship:mass, 0.001).
    set cgAMax0      to max(aMax, 0.001). 
    if not cgGateFixed set cgVGate to cgVGateDes.
    set cgPhase      to "A".
    set cgTerminal   to false.
    set cgHT         to cgEndHeight.
    set cgLastT      to time:seconds.
    set cgDist       to v(0,0,0).
    set cgLastVel    to cgToSurf(velocity:surface).
    set cgLastThrAcc to cgToSurf(facing:forevector * throttle * aMax).
    set cgLastAtot   to v(0,0,0).
    set CatchThrot   to cgThrFloorA.
    set cgBStart     to 0.
    set cgHBrakeL    to false.
    set cgLastDir    to -velocity:surface:normalized.
    set CatchSteer   to lookDirUp(-velocity:surface, RollVector).
    set cgH          to vxcl(up:vector, TheTowerHeadingVector):normalized.
    set cgDE         to 24*Scale^0.5.
    set cgActive     to true.
}


clearscreen.
print "Booster Nominal Operation, awaiting command..".

print ShipType + "-Ship + " + HSRType + "-HSR + " + BoosterType + "-Booster ".
print "--> RandomFlipDir:" + RandomFlip.

set OnceShipName to false.
set ShipConnectedToBooster to true.
set ConnectedMessage to false.
set PreDockPos to false.
set TelemetryTimer to time:seconds.
set dbactive to false.



on ag10 {
    set GD to true.
    set GDlamp:style:bg to "starship_img/telemetry_fuel".
    return true.
} 
on ag9 {
    set GD to false.
    set GDlamp:style:bg to "starship_img/telemetry_fuel_bg".
    return true.
} 

on ag8 {
    if not BoostBackComplete and RSS {
        set HSRJet to false.
        set message0:text to message0:text + "  <size=10>NoHSRjet</size>".
    }
    return true.
} 

on ag5 {
    if not BoosterStaticFireRunning and not ShipConnectedToBooster and ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
        set ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
        BoosterStaticFire().
    }
    wait 0.
    return true.
}

wait 0.

if BoosterSingleEngines {
    for gimbalEng in BoosterSingleEnginesRC {
        if gimbalEng:hassuffix("activate") gimbalEng:getmodule("ModuleGimbal"):SetField("gimbal limit", 85/Scale).
    }
}
else if FNBBooster {
    if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 65).
    MidGimbMod:SetField("gimbal limit", 65).
    CtrGimbMod:SetField("gimbal limit", 65).
}
else {
    if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 80/Scale).
    MidGimbMod:SetField("gimbal limit", 80/Scale).
    CtrGimbMod:SetField("gimbal limit", 85/Scale).
}
set MaxQ to false.
set Hotstaging to false.
set SECO to false.
set qCheck to 1.

when time:seconds > TelemetryTimer + 0.03 then {
    GUIupdate().
    set TelemetryTimer to time:seconds.
    return true.
}



when MaxQ then {
    set ClockHeader:text to "Max Q".
    set MaxQTime to time:seconds.
    when MaxQTime + 4 < time:seconds then set ClockHeader:text to MissionName.
}
when Hotstaging then {
    set ClockHeader:text to "Hotstaging".
    set HotstagingTime to time:seconds.
    when HotstagingTime + 5 < time:seconds then set ClockHeader:text to MissionName.
} 
when SECO then {
    set ClockHeader:text to "SECO".
    set SECOTime to time:seconds.
    when SECOTime + 4 < time:seconds then set ClockHeader:text to MissionName.
} 

wait 0.1.

until False {
    if SHIP:PARTSNAMED("SEP.23.SHIP.BODY"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.BODY.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.DEPOT"):LENGTH = 0 and SHIP:PARTSNAMED("BLOCK-2.MAIN.TANK"):LENGTH = 0 and ship:partsnamed("FNB.BL2.LOX"):length = 0 and ship:partsnamed("FNB.BL3.LOX"):length = 0 and ship:partsnamed("SEP.25.SHIP.CORE"):length = 0 and not ConnectedMessage {
        set ShipConnectedToBooster to false.
        //print("ShipFalse").
    } 
    else {
        set ShipConnectedToBooster to true.
        //print("ShipTrue").
    }
    if not OnceShipName {
        set starship to ship:name.
        set OnceShipName to true.
    }
    if showTelemetry bTelemetry:show().
    if ShipConnectedToBooster = "false" and not (ship:status = "LANDED") and altitude > 10000 {
        Boostback().
    }
    //wait until false.
    if alt:radar < 150 and alt:radar > 20 and ship:mass - ship:drymass < 60 and ship:partstitled("Starship Orbital Launch Integration Tower Base"):length = 0  and not (LandSomewhereElse) { //and not (RSS)
        if homeconnection:isconnected {
            if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                if L:haskey("Auto-Stack") {
                    if L["Auto-Stack"] = true and not BoosterType:contains("Block3") {
                        setLandingZone().
                        setTargetOLM().
                        if not PreDockPos {
                            AfterLandingTowerOperations().
                        } else {
                            BoosterDocking().
                        }
                        
                    }
                }
            }
        }
    }
    set command to "".
    UNTIL NOT CORE:MESSAGES:EMPTY {}
    SET RECEIVED TO CORE:MESSAGES:POP.
    print "Message: " + RECEIVED:CONTENT.
        if RECEIVED:CONTENT:CONTAINS(",") {
            set message to RECEIVED:CONTENT:SPLIT(",").
            set command to message[0].
            if message:length > 1 {
                if message:length = 2 set MesParameter to message[1].
            }
        }
    IF RECEIVED:CONTENT = "Boostback" {
        print RandomFlip.
        Boostback().
    } else if RECEIVED:CONTENT = "HSRJet"{
        set HSRJet to true.
    } 
    else if RECEIVED:CONTENT = "NoHSRJet" {
        set HSRJet to false.
    }
    else if command = "Arms" {
        set oldArms to MesParameter.
        print "Old Arms: " + oldArms.
    }
    else if RECEIVED:CONTENT = "Depot" {
        set Depot to true.
    }
    else if RECEIVED:CONTENT = "ShipDetected" {
        set ConnectedMessage to true.
    }
    else if RECEIVED:CONTENT = "Countdown" {
        set missionTimer to time:seconds.
        set missionTimer to missionTimer + TMinusCountdown.
    }
    else if command = "ScaleT" {
        bTelemetry:hide().
        set TScale to MesParameter:toscalar.
        CreateTelemetry().
        wait 0.2.
        reboot.
        bTelemetry:show().
    }
    else if command = "IgnChance" {
        set BBIgn to message[1]:toscalar.
        set LBIgnC to message[2]:toscalar.
        set LBIgnM to message[3]:toscalar.
        set ifIgn to message[4]:toscalar.
    }
    else if command = "fullAuto" {
        if MesParameter = "true" set fullAuto to true.
        else set fullAuto to false.
    }
    else if command = "showTelemetry" {
        if MesParameter = "True" set showTelemetry to true.
        else set showTelemetry to false.
        wait 0.
        if showTelemetry bTelemetry:show().
        else bTelemetry:hide().
    }
    else if command = "highSplash" {
        if MesParameter = "true" set highSplash to true.
        else set highSplash to false.
        print "HighSplashdown: " + highSplash.
    }
    else if command = "MissionName" {
        set MissionName to MesParameter.
        set ClockHeader:text to MissionName.
    }
    else if RECEIVED:CONTENT = "Hotstaging" {
        set Hotstaging to true.
    }
    else if RECEIVED:CONTENT = "SECO" {
        set SECO to true.
    }
    else if command = "TMinusCountdown" {
        set TMinusCountdown to MesParameter:toscalar.
    }
    else if command = "Bl3LndProf" {
        set Bl3LndProf to MesParameter.
    }
    else if RECEIVED:content = "StaticFire" {
        if not BoosterStaticFireRunning and ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
            set ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
            BoosterStaticFire().
        }
        sendMessage(processor(volume("Starship")),"bStaticFireFinished").
    }
    ELSE {
        PRINT "Unexpected message: " + RECEIVED:CONTENT.
    }
    wait 0.01.
}


function BoosterStaticFire {
    if (BoosterSingleEngines or defined BoosterEngines) and defined bLOXTank and defined bCH4Tank {
        set BoosterStaticFireRunning to true.
        set LaunchStand to ship:partstitled("Starship Orbital Launch Mount")[0].
        for x in range(0, LaunchStand:modules:length) {
            if LaunchStand:getmodulebyindex(x):hasaction("toggle fueling") or LaunchStand:getmodulebyindex(x):name:contains("ModuleGenerator") { 
                set FuelingModuleNr to x+1.
                break.
            }
        }
        if boosterCH4 < 8 or boosterLOX < 90 {
            hudtext("Fueling..",8,2,18,yellow,false).
            if LaunchStand:getmodulebyindex(FuelingModuleNr):HasEvent("Start Fueling") {
                LaunchStand:getmodulebyindex(FuelingModuleNr):DoEvent("Start Fueling").
            }
            until boosterCH4 > 16 and boosterLOX > 90 {
                for res in bCMNDome:resources {
                    if res:name:contains("Ox") {
                        if boosterLOX < 91 set res:enabled to true.
                        else set res:enabled to false.
                    }
                    if res:name:contains("Methane") {
                        if boosterCH4 < 17 set res:enabled to true.
                        else set res:enabled to false.
                    }
                }
                if BoosterType:contains("Block3") {
                    for res in bLOXTank:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                    for res in BoosterEngines[0]:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                    for res in bCH4Tank:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                    for res in FWD:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                }
                wait 0.2.
            }
            if LaunchStand:getmodulebyindex(FuelingModuleNr):HasEvent("Stop Fueling") {
                LaunchStand:getmodulebyindex(FuelingModuleNr):DoEvent("Stop Fueling").
            }
        }
        HUDTEXT("Initiating Static Fire..", 10, 2, 24, yellow, false).
        CheckFuel().
        if LFBooster > LFBoosterFuelCutOff {
            for res in bCH4Tank:resources {
                if res:name:contains("Methane") or res:name = "LiquidFuel" set res:enabled to false.
            }
        }
        if OxBooster/OxBoosterCap < 0.9 or LFBooster < LFBoosterFuelCutOff {
            RefuelBooster().
            until BoosterFueled {wait 0.03.}
        }
        for res in bCH4Tank:resources {
            if res:name:contains("Methane") or res:name = "LiquidFuel" set res:enabled to true.
        }
        set missionTimer to time:seconds + 15.
        until time:seconds - missionTimer > -10 {
            wait 0.03.
        }
        sendMessage(processor(volume("OrbitalLaunchMount")), "StaticFire,"+missionTimer).
        until time:seconds - missionTimer > -2 {
            wait 0.03.
        }
        lock throttle to 1.
        if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
        wait 0.
        if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleEnginesFX"):doaction("activate engine", true).
        else {
            for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") if eng:activate.
        }
        until time:seconds - missionTimer > -1 {
            wait 0.03.
        }
        if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true). 
        else {
            set y to 0.
            for eng in BoosterSingleEnginesRB {
                if y = 3 or y = 7 or y = 11 or y = 15  or y = 19 {}
                else if eng:hassuffix("activate") if eng:activate.
                set y to y + 1.
            }
            set inactiveEng to List(3,7,11,15,19).
        }
        until time:seconds - missionTimer > -0.3 {
            wait 0.03.
        }
        if BoosterSingleEngines {
            set y to 0.
            for eng in BoosterSingleEnginesRB {
                if eng:hassuffix("activate") if inactiveEng:contains(y) if eng:activate.
                set y to y + 1.
            }
        }
        until time:seconds - missionTimer > 6 {
            wait 0.03.
        }
        if BoosterSingleEngines {
        set y to 0.
        until y > 3 {
            if BoosterSingleEnginesRB[y]:hassuffix("activate") BoosterSingleEnginesRB[y]:shutdown.
            if BoosterSingleEnginesRB[y+4]:hassuffix("activate") BoosterSingleEnginesRB[y+4]:shutdown.
            if BoosterSingleEnginesRB[y+8]:hassuffix("activate") BoosterSingleEnginesRB[y+8]:shutdown.
            if BoosterSingleEnginesRB[y+12]:hassuffix("activate") BoosterSingleEnginesRB[y+12]:shutdown.
            if BoosterSingleEnginesRB[y+16]:hassuffix("activate") BoosterSingleEnginesRB[y+16]:shutdown.
            set y to y + 1.
            wait 0.05.
        }
        set y to 0.
        until y > 1 {
            if BoosterSingleEnginesRC[y+3]:hassuffix("activate") BoosterSingleEnginesRC[y+3]:shutdown.
            if BoosterSingleEnginesRC[y+5]:hassuffix("activate") BoosterSingleEnginesRC[y+5]:shutdown.
            if BoosterSingleEnginesRC[y+7]:hassuffix("activate") BoosterSingleEnginesRC[y+7]:shutdown.
            if BoosterSingleEnginesRC[y+9]:hassuffix("activate") BoosterSingleEnginesRC[y+9]:shutdown.
            if BoosterSingleEnginesRC[y+11]:hassuffix("activate") BoosterSingleEnginesRC[y+11]:shutdown.
            set y to y + 1.
            wait 0.05.
        }
        if BoosterSingleEnginesRC[0]:hassuffix("activate") BoosterSingleEnginesRC[0]:shutdown.
        if BoosterSingleEnginesRC[1]:hassuffix("activate") BoosterSingleEnginesRC[1]:shutdown.
        if BoosterSingleEnginesRC[2]:hassuffix("activate") BoosterSingleEnginesRC[2]:shutdown.
        }
        else {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
            wait 0.2.
            BoosterEngines[0]:getmodule("ModuleEnginesFX"):doaction("shutdown engine", true).
        }
        lock throttle to 0.
        unlock throttle.
        until time:seconds - missionTimer > 10 {
            wait 0.03.
        }
        hudtext("Static Fire Complete",3,5,24,green,true).
        set BoosterStaticFireRunning to false.
    }
    set BoosterStaticFireRunning to false.
}

function RefuelBooster {
    sendMessage(Processor(volume("OrbitalLaunchMount")), "ToggleReFueling,true").
    until BoosterFueled {
        CheckFuel().
        if OxBooster/OxBoosterCap > 0.9 and LFBooster > LFBoosterFuelCutOff set BoosterFueled to true.
    }
    sendMessage(Processor(volume("OrbitalLaunchMount")), "ToggleReFueling,false").
}


function Boostback {
    set Idle to false.
    set RollVector to -vxcl(up:vector,facing:forevector).
    if BoosterSingleEngines for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
    wait until SHIP:PARTSNAMED("SEP.23.SHIP.BODY"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.BODY.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.DEPOT"):LENGTH = 0 and ship:partsnamed("FNB.BL2.LOX"):length = 0 and ship:partsnamed("FNB.BL3.LOX"):length = 0 and ship:partsnamed("SEP.25.SHIP.CORE"):length = 0.
    wait 0.001.
    set ShipConnectedToBooster to false.
    set ConnectedMessage to false.
    set config:ipu to 1500.
    rcs off.
    set steeringmanager:maxstoppingtime to 2.
    set bAttitude:style:bg to "starship_img/booster".
    set steeringManager:pitchpid:kd to 0.5.
    set steeringManager:yawpid:kd to 0.5.


    if RandomFlip set targetAp to ship:apoapsis - 200*Scale.
    else if BoosterType:contains("Block3") set targetAp to ship:apoapsis + 6000*Scale.
    else set targetAp to ship:apoapsis + 800*(Scale^1.5).


    setLandingZone().
    setTargetOLM().

    set ApproachUPVector to (landingzone:position - body:position):normalized.
    set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
    set ErrorVector to vxcl(up:vector, ship:position - landingzone:position).
    
    SteeringCorrections().

    if not BoosterType:contains("Block3") and SinglePartBooster BoosterCore:controlfrom().
    if BoosterType:contains("Block3")
        set Bl3LndProf to true.
    if HSRJet set RadarAltOffset to BoosterHeight * 0.6.
    else set RadarAltOffset to BoosterHeight.

    if verticalspeed > 0 {
        set rebooted to false.
        if ship:partsnamed(HSRpartname):length = 0 and not BoosterType:contains("Block3") {
            set Block1HSR to true.
            set HSRJet to true.
        }
        set SeparationTime to time:seconds.
        lock FlipAngle to vang(vxcl(up:vector, facing:forevector), vxcl(up:vector, -ErrorVector)).

        set LaunchPitch to vAng(up:vector, facing:forevector).
        set PitchStrength to ((LaunchPitch)/45)^3.
        if RandomFlip {
            set rndPitch to round(random(),1).
            if rndPitch < 0.44 set PitchStrength to -PitchStrength.

            set rndYaw to round(random(),1).
            set YawStrength to max(round(random(),1),0.3).
            if rndYaw < 0.44 set YawStrength to -2.5*YawStrength.
            if 0.4 > YawStrength and YawStrength > -0.4 set PitchStrength to PitchStrength*1.5.
            if abs(YawStrength) + abs(PitchStrength) < 2.4 set PitchStrength to PitchStrength * (1 + 2.4-abs(YawStrength) + abs(PitchStrength)).

            set ship:control:pitch to -2 * PitchStrength.
            set ship:control:yaw to -2 * YawStrength.
            if not RSS set FlipTime to 4.4.
            else set FlipTime to 4.2.
        } else {
            if BoosterType:contains("Block3") set ship:control:pitch to -3.8 * PitchStrength. else 
            set ship:control:pitch to 3.8 * PitchStrength.
            set ship:control:yaw to 0.
            if not RSS set FlipTime to 4.5.
            else set FlipTime to 5.4.
        }
        set steeringManager:pitchts to 3.
        set steeringManager:yawts to 3.
        unlock steering.
        set ship:name to "Booster".
        wait 0.
        rcs on.
        lock throttle to 0.66.
        if not BoosterType:contains("Block3") when time:seconds > SeparationTime + 0.5 then {lock throttle to 0.95.}
        sas off.
        set SteeringManager:ROLLCONTROLANGLERANGE to 3.
        set SteeringManager:rollts to 4.
        wait 0.1.
        HUDTEXT("Performing Boostback Burn..", 30, 2, 20, green, false).
        set ship:name to "Booster".
        clearscreen.
        print "Starting Boostback".
        set CurrentTime to time:seconds.
        set kuniverse:timewarp:warp to 0.
        bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
        FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
        if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
        if not BoosterSingleEngines MidGimbMod:doaction("lock gimbal", true).
        if not BoosterSingleEngines CtrGimbMod:SetField("gimbal limit", 100).
        if not BoosterSingleEngines and Block3Cluster Mid2GimbMod:doaction("lock gimbal", true).
        if BoosterSingleEngines {
            set x to 1.
            until x > 3 {
                if BoosterSingleEnginesRC[x-1]:hassuffix("activate") BoosterSingleEnginesRC[x-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 75).
                set x to x + 1.
            }
            set x to 1.
            until x > 3 {
                if BoosterSingleEnginesRC[x-1]:hassuffix("activate") set BoosterSingleEnginesRC[x-1]:gimbal:lock to false.
                set x to x + 1.
            }
        }
        SteeringCorrections().
        
        
        

        if RSS {
            SetLoadDistances(1750000).
        }
        else if KSRSS {
            SetLoadDistances(1500000).
        }
        else {
            SetLoadDistances(355000).
        }


        wait 0.001.
        if defined L and not starship:contains("Starship") {
            if L:haskey("Ship Name") {
                set starship to L["Ship Name"].
                until ShipFound or verticalspeed < 0 or ShipNotFound {
                    list targets in tgtlist.
                    for tgt in tgtlist {
                        if (tgt:name) = (starship) {
                            set ShipFound to true.
                            print tgt:name.
                            wait 0.001.
                        }
                    }
                    if not (ShipFound) {
                        set waittimer to time:seconds.
                        when waittimer + 3 > time:seconds then {
                            for tgt in tgtlist {
                                if tgt:name:contains("Starship") and (tgt:status = "SUB_ORBITAL" or tgt:status = "FLYING" or tgt:status = "ORBITAL")
                                    if tgt:orbit:periapsis < ship:body:atm:height {
                                        set ShipFound to true.
                                        print tgt:name.
                                        set starship to tgt:name.
                                        wait 0.001.
                                    }
                            }
                            if not ShipFound set ShipNotFound to true.
                        }
                    }
                    wait 0.
                }
            }
        } else if starship:contains("Starship") {
            set ShipFound to true.
        }

        if ship:partsnamed(HSRpartname):length = 0 {
            set ship:name to "Booster".
            set Block1HSR to true.
        }

        

        set flipStartTime to time:seconds.

        when time:seconds > flipStartTime + FlipTime*0.8 then {
            lock SteeringVector to lookdirup(vxcl(up:vector, -ErrorVector), up:vector + facing:topvector*1.1).
            lock steering to SteeringVector.
        }

        //Middle Restart
        if not BoosterType:contains("Block3") { 
            when time:seconds > flipStartTime + FlipTime*0.8 and verticalspeed > 0 then {
                lock throttle to 0.6.
                wait 0.01.
                if BoosterSingleEngines {
                    set x to 1.
                    until x > 3 {
                        if BoosterSingleEnginesRC[x-1]:hassuffix("activate") set BoosterSingleEnginesRC[x-1]:gimbal:lock to false.
                        if BoosterSingleEnginesRC[x-1]:hassuffix("activate") BoosterSingleEnginesRC[x-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 50).
                        set x to x + 1.
                    }
                    set tEngStart to time:seconds.
                    if random() < BBIgn/100 if BoosterSingleEnginesRC[3]:hassuffix("activate") BoosterSingleEnginesRC[3]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRC[8]:hassuffix("activate") BoosterSingleEnginesRC[8]:activate.
                    when time:seconds - tEngStart > 0.24 then {
                        if random() < BBIgn/100 if BoosterSingleEnginesRC[4]:hassuffix("activate") BoosterSingleEnginesRC[4]:activate.
                        if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[9]:hassuffix("activate") BoosterSingleEnginesRC[9]:activate.
                        when time:seconds - tEngStart > 0.48 then {
                            if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[6]:hassuffix("activate") BoosterSingleEnginesRC[6]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRC[11]:hassuffix("activate") BoosterSingleEnginesRC[11]:activate.
                            when time:seconds - tEngStart > 0.72 then {
                                if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[7]:hassuffix("activate") BoosterSingleEnginesRC[7]:activate.
                                if random() < BBIgn/100 if BoosterSingleEnginesRC[12]:hassuffix("activate") BoosterSingleEnginesRC[12]:activate.
                                when time:seconds - tEngStart > 0.96 then {
                                    if random() < BBIgn/100 if BoosterSingleEnginesRC[5]:hassuffix("activate") BoosterSingleEnginesRC[5]:activate.
                                    if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[10]:hassuffix("activate") BoosterSingleEnginesRC[10]:activate.
                                    set EC to true.
                                }
                            }
                        }
                    }
                }
                else {
                    if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 90).
                    MidGimbMod:SetField("gimbal limit", 90).
                    MidGimbMod:doaction("free gimbal", true).
                    if Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
                    if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                        set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
                    }
                    if Mode = "Middle Inner" or Mode = "Raptor_3_Inner" or Mode = "Inner" {} else {
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                        wait 0.
                        if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                            set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
                        }
                        if Mode = "Raptor_3_2Inner" or Mode = "2Inner" BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                    }
                }
            }
        }
        else {
            when (vAng(facing:forevector, vxcl(up:vector, -ErrorVector)) < 100 and time:seconds > flipStartTime + FlipTime*0.8) or time:seconds > flipStartTime + FlipTime * 1.5 then {
                if BoosterSingleEngines {
                    set tEngStart to time:seconds.
                    for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:activate.
                    when time:seconds - tEngStart > 0.8 then {
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[0]:hassuffix("activate") BoosterSingleEnginesRB[0]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[2]:hassuffix("activate") BoosterSingleEnginesRB[2]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[4]:hassuffix("activate") BoosterSingleEnginesRB[4]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[6]:hassuffix("activate") BoosterSingleEnginesRB[6]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[8]:hassuffix("activate") BoosterSingleEnginesRB[8]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[10]:hassuffix("activate") BoosterSingleEnginesRB[10]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[12]:hassuffix("activate") BoosterSingleEnginesRB[12]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[14]:hassuffix("activate") BoosterSingleEnginesRB[14]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[16]:hassuffix("activate") BoosterSingleEnginesRB[16]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[18]:hassuffix("activate") BoosterSingleEnginesRB[18]:activate.
                        when time:seconds - tEngStart > 1.2 then {
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[1]:hassuffix("activate") BoosterSingleEnginesRB[1]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[3]:hassuffix("activate") BoosterSingleEnginesRB[3]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[5]:hassuffix("activate") BoosterSingleEnginesRB[5]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[7]:hassuffix("activate") BoosterSingleEnginesRB[7]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[9]:hassuffix("activate") BoosterSingleEnginesRB[9]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[11]:hassuffix("activate") BoosterSingleEnginesRB[11]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[13]:hassuffix("activate") BoosterSingleEnginesRB[13]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[15]:hassuffix("activate") BoosterSingleEnginesRB[15]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[17]:hassuffix("activate") BoosterSingleEnginesRB[17]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[19]:hassuffix("activate") BoosterSingleEnginesRB[19]:activate.
                        }
                    }
                }
                else {
                    if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 90).
                    MidGimbMod:SetField("gimbal limit", 90).
                    MidGimbMod:doaction("free gimbal", true).
                    set tEngStart to time:seconds.
                    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                    when time:seconds - tEngStart > 0.95 then BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                }
                when ship:groundspeed < 120 then {
                    if BoosterSingleEngines {
                        set tEngStop to time:seconds.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[0]:hassuffix("activate") BoosterSingleEnginesRB[0]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[2]:hassuffix("activate") BoosterSingleEnginesRB[2]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[4]:hassuffix("activate") BoosterSingleEnginesRB[4]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[6]:hassuffix("activate") BoosterSingleEnginesRB[6]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[8]:hassuffix("activate") BoosterSingleEnginesRB[8]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[10]:hassuffix("activate") BoosterSingleEnginesRB[10]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[12]:hassuffix("activate") BoosterSingleEnginesRB[12]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[14]:hassuffix("activate") BoosterSingleEnginesRB[14]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[16]:hassuffix("activate") BoosterSingleEnginesRB[16]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[18]:hassuffix("activate") BoosterSingleEnginesRB[18]:shutdown.
                        when time:seconds - tEngStop > 0.3 then {
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[1]:hassuffix("activate") BoosterSingleEnginesRB[1]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[3]:hassuffix("activate") BoosterSingleEnginesRB[3]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[5]:hassuffix("activate") BoosterSingleEnginesRB[5]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[7]:hassuffix("activate") BoosterSingleEnginesRB[7]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[9]:hassuffix("activate") BoosterSingleEnginesRB[9]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[11]:hassuffix("activate") BoosterSingleEnginesRB[11]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[13]:hassuffix("activate") BoosterSingleEnginesRB[13]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[15]:hassuffix("activate") BoosterSingleEnginesRB[15]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[17]:hassuffix("activate") BoosterSingleEnginesRB[17]:shutdown.
                            if random() < BBIgn/100 if BoosterSingleEnginesRB[19]:hassuffix("activate") BoosterSingleEnginesRB[19]:shutdown.
                            for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
                        }
                    }
                    else {
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                    }
                }
            }
        }
        when time:seconds > flipStartTime + FlipTime*0.75 or vAng(facing:forevector, vxcl(up:vector, -ErrorVector)) < 90 then {
            set ship:control:neutralize to true.
            set steeringmanager:maxstoppingtime to 1 + FlipAngle/(300*Scale) * FlipTime.
        }

        //show Poll HUD
        //activate yaw and neutralize on
        when time:seconds > flipStartTime + FlipTime or vAng(facing:forevector, -vxcl(up:vector,velocity:surface)) < 60 
                or vAng(vxcl(up:vector, -ErrorVector),facing:forevector) < 70 and vAng(up:vector,facing:forevector) > 90 then {
            set steeringmanager:yawtorquefactor to 0.9.
            set steeringmanager:maxstoppingtime to 1*Scale + FlipAngle/(260*Scale) * FlipTime.
            set steeringManager:rollcontrolanglerange to 70.
            set steeringManager:rolltorquefactor to 6.
            lock throttle to 0.75.
            set FC to true.
            if not fullAuto bGUI:show().
            if fullAuto bGUI:hide().
        }
        when time:seconds > flipStartTime + FlipTime * 1.24 then {
            set steeringmanager:maxstoppingtime to 0.8 + FlipAngle/(220*Scale) * FlipTime.
            unlock FlipAngle.
        }

        //increase yaw steering
        when time:seconds > flipStartTime + 10 then {
            set steeringmanager:yawtorquefactor to 0.7.
            set steeringmanager:maxstoppingtime to 0.6.
            set config:ipu to 1500.
            rcs on.
        }
        when BoostBackComplete then 
            set steeringmanager:yawtorquefactor to 0.1.

        when ((time:seconds > flipStartTime + 45 and RSS) or (time:seconds > flipStartTime + 55 and KSRSS)) or (time:seconds > flipStartTime + 50 and not (RSS or KSRSS)) then {
            if not fullAuto Go:hide().
            set NoGo:text to "<color=red>ABORT</color>".
            if not GfC and not fullAuto {
                NoGo:hide().
            }
        }
        when time:seconds > flipStartTime + 140 then { 
            set steeringmanager:yawtorquefactor to 1.
        }
        
        set SteeringManager:pitchtorquefactor to 1.
        SteeringCorrections().
        

        until vang(vxcl(up:vector, facing:forevector), vxcl(up:vector, -ErrorVector)) < 98 and AllSet or verticalspeed < -50 {
            SteeringCorrections().
            if ship:partsnamed(HSRpartname):length = 0 {
                set ship:name to "Booster".
                set Block1HSR to true.
            }
            //set ErrorVectorDraw to vecdraw(v(0,0,0), -40 * ErrorVector:normalized, blue, "ErrorVector", 20, true, 0.005, true, true).
            if (RadarAlt < 95000 and RSS) or (RadarAlt < 69000 and not (RSS)) {
                if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
            }
            if ErrorVector = v(0,0,0) and not FailureMessage and time:seconds > flipStartTime + 1 {
                //HUDTEXT("FAR failure! Please restart KSP..", 30, 2, 22, red, false).
                set FailureMessage to true.
            }
            rcs on.
            if FC PollUpdate().
            wait 0.05.
        }


        if RSS {
            lock throttle to max(min(-(LngError + BoosterGlideDistance - 1000) / 5000 + 0.01, 10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass)), 0.33).
        }
        else {
            lock throttle to max(min(-(LngError + BoosterGlideDistance - 1000) / 2500 + 0.01, 10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass)), 0.33).
        }
        if BoosterType:contains("Block3") lock SteeringVector to lookdirup(vxcl(up:vector, -ErrorVector) + (targetAp-apoapsis)*up:vector*(ErrorVector:mag/32000*Scale), up:vector).
        else lock SteeringVector to lookdirup(vxcl(up:vector, -ErrorVector) + (targetAp-apoapsis)*up:vector*(ErrorVector:mag/32000*Scale), -up:vector).
        lock steering to SteeringVector.


        when time:seconds > flipStartTime + 30 then {
            if LFBooster > LFBoosterCap * 0.3 {
                if SinglePartBooster BoosterCore:activate.
                else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
            }
            set config:ipu to 1500.
            set steeringManager:showfacingvectors to false.
            set steeringManager:showangularvectors to false.
        }
        when ship:groundspeed < 50 then {
            if LFBooster > LFBoosterCap * 0.16 {
                if SinglePartBooster BoosterCore:activate.
                else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
            }
            if RSS {
                lock throttle to min(0.8,max(min((-(LngError + BoosterGlideDistance - 1000) / 5000 + 0.01), (10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass))), 0.33)).
            }
            else {
                lock throttle to min(0.8,max(min((-(LngError + BoosterGlideDistance - 1000) / 2500 + 0.01), (10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass))), 0.33)).
            }
        }
        set changed to false.
        set lastCheck to GfC.
        set FailTimer to time:seconds.

        until (ErrorVector:mag < BoosterGlideDistance + 5400 * Scale) or verticalspeed < -60 or BoostBackComplete {
            if not GfC = lastCheck {
                set changed to true.
                set lastCheck to GfC.
            }
            if GfC and changed {
                setLandingZone().
                setTargetOLM().
                set changed to false.
            }
            else if not GfC and changed or cAbort {
                set landingzone to offshoreSite.
                set changed to false.
            }
            if random() < ifIgn/200 and BoosterSingleEngines and time:seconds - FailTimer > 3 {
                set FailTimer to time:seconds.
                set failedEngNr to 1+floor(random()*12).
                if BoosterSingleEnginesRC[failedEngNr-1]:hassuffix("activate") BoosterSingleEnginesRC[failedEngNr-1]:shutdown.
            } else set FailTimer to time:seconds.
            SteeringCorrections().
            if kuniverse:timewarp:warp > 1 and LngError < -14000*Scale {set kuniverse:timewarp:warp to 1.}
            else if kuniverse:timewarp:warp > 0 and LngError > -14000*Scale {set kuniverse:timewarp:warp to 0.}
            PollUpdate().
            SetBoosterActive().
            wait 0.05.
        }


        if BoosterSingleEngines {
            set x to 1.
            for eng in BoosterSingleEnginesRC {
                if x = 1 or x = 2 or x = 3 {} else {
                    if eng:hassuffix("activate") {
                        eng:shutdown.
                        set eng:gimbal:lock to true.
                    }
                }
                set x to x + 1.
            }
        }
        else {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
            MidGimbMod:doaction("lock gimbal", true).
            wait 0.
            if Block3Cluster {
                Mid2GimbMod:doaction("lock gimbal", true).
                BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
            }
        }
        if LFBooster > LFBoosterCap * 0.1 {
            if SinglePartBooster BoosterCore:activate.
            else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
        } else {
            if SinglePartBooster BoosterCore:shutdown.
            else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
        }
        set steeringManager:rolltorquefactor to 4.
        if HSRType:contains("Block3") set HSRJet to false.

        until (LngError + 50 > -BoosterGlideDistance and LFBooster < LFBoosterFuelCutOff * 2) or (LngError + 50 > -BoosterGlideDistance*1.04) or verticalspeed < -280 or BoostBackComplete {
            if not GfC = lastCheck {
                set changed to true.
                set lastCheck to GfC.
            }
            if GfC and changed {
                setLandingZone().
                setTargetOLM().
                set changed to false.
            }
            else if not GfC and changed or cAbort {
                set landingzone to offshoreSite.
                set changed to false.
            }
            SteeringCorrections().
            if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
            PollUpdate().
            SetBoosterActive().
            wait 0.03.
        }
        if BoosterSingleEngines {
            set x to 1.
            until x > 3 {
                if BoosterSingleEnginesRC[x-1]:hassuffix("activate") {
                    BoosterSingleEnginesRC[x-1]:shutdown.
                    set BoosterSingleEnginesRC[x-1]:gimbal:lock to true.
                }
                set x to x + 1.
            }
        }
        unlock throttle.
        lock throttle to 0.
        set BoostBackComplete to true.


        PollUpdate().

        if GfC and HSRJet {
            HUDTEXT("GO for Catch, HSR-Jettison", 8, 2, 20, green, false).
            if not KSRSS and not RSS {
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 15.
            } else {
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 12.
            }
        } else if GfC and not HSRJet {
            HUDTEXT("GO for Catch, NO HSR-Jettison", 8, 2, 20, green, false).
            if not KSRSS and not RSS {
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 10.
            } else {
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 8.
            }
        } else if not GfC and HSRJet {
            if WobblyBooster {HUDTEXT("Wobbly Booster Detected", 8, 2, 20, red, false).}
            HUDTEXT("Booster offshore divert, HSR-Jettison", 8, 2, 20, yellow, false).
            set offshoreDivert to true.
        } else if not GfC and not HSRJet {
            if WobblyBooster {HUDTEXT("Wobbly Booster Detected", 8, 2, 20, red, false).}
            HUDTEXT("Booster offshore divert, NO HSR-Jettison", 8, 2, 20, yellow, false).
            set offshoreDivert to true.
        }

        if offshoreDivert and highSplash
            lock RadarAlt to alt:radar - RadarAltOffset - MZHeight.


        if not BoosterSingleEngines and Bl3LndProf and not BoosterType:contains("Block3") set Bl3LndProf to false.

        
        if GfC {
            when not GfC then {
                if RadarAlt < 6000 {}
                else {
                    set cAbort to true.
                    set landingzone to offshoreSite.
                    addons:tr:settarget(landingzone).
                    NoGo:hide().
                    if RadarAlt > 18000 {HUDTEXT("Booster offshore divert", 10, 2, 20, red, false).}
                    set ApproachUPVector to (landingzone:position - body:position):normalized.
                    set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
                    if (ErrorVector:mag < BoosterGlideDistance or ErrorVector:mag > 1.8*BoosterGlideDistance) and not GfC {
                        if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                            latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                    addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                        else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                            latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                    addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                        else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                            latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                    addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                        else set landingzone to 
                            latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                    addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                        addons:tr:settarget(landingzone).
                    }
                }
            }
        } else {
            set landingzone to offshoreSite.
            addons:tr:settarget(landingzone).
            NoGo:hide().
            SteeringCorrections().
            if ErrorVector:mag < BoosterGlideDistance {
                if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                else set landingzone to 
                    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                addons:tr:settarget(landingzone).
            }
        }

        if (abs(LngError - LngCtrlPID:setpoint) > BoosterGlideDistance) and not GfC {
            set landingzone to addons:tr:IMPACTPOS.
            if ErrorVector:mag < 2*BoosterGlideDistance {
                if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                else set landingzone to 
                    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                addons:tr:settarget(landingzone).
            }
            addons:tr:settarget(landingzone).
            set LandSomewhereElse to true.
        }


        wait 0.01.

        
        
        set turnTime to time:seconds.

        if not BoosterSingleEngines CtrGimbMod:doaction("lock gimbal", true).

        set Planet1G to CONSTANT():G * (ship:body:mass / (ship:body:radius * ship:body:radius)).

        set SteeringManager:pitchtorquefactor to 1.
        set SteeringManager:yawtorquefactor to 0.1.
        

        if LFBooster > LFBoosterFuelCutOff {
            if SinglePartBooster BoosterCore:activate.
            else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
        }

        if HSRType:contains("Block3") set HSRJet to false.

        if HSRJet set RadarAltOffset to BoosterHeight * 0.6.
        else set RadarAltOffset to BoosterHeight.

        bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 60).
        FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 60).
        if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 60).

        if not Bl3LndProf {
            set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.07.
        }

        set FuelDump to false.
        if HSRJet and defined HSR and not BoosterType:contains("Block3") {
            when time:seconds - turnTime > 2 then {
                FWD:getmodule("ModuleDecouple"):DOACTION("Decouple", true).
                set RenameHSR to false.
                wait 0.1.
                if not Block1HSR and kuniverse:activevessel:partsnamed("SEP.25.BOOSTER.CORE"):length = 0 and kuniverse:activevessel:partsnamed("SEP.23.BOOSTER.INTEGRATED"):length = 0 and kuniverse:activevessel:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 {
                    set RenameHSR to true.
                    kuniverse:forceactive(vessel("Booster Ship")).
                    HUDTEXT("Switching focus back to Booster - " + Block1HSR, 16, 2, 20, yellow, false).
                } 
                HUDTEXT("HSR-Jettison confirmed.. Rotating Booster for re-entry and landing..", 20, 2, 20, green, false).
                set Rotating to true.
                if not Block1HSR and RenameHSR {
                    if vessel("Booster"):partsnamed(HSRpartname):length > 0 set vessel("Booster"):name to "Booster HSR".
                }
                if kuniverse:activevessel:partsnamed(HSRpartname):length = 0 set kuniverse:activevessel:name to "Booster".
                set ShortBurst to time:seconds.
                rcs on.
                when ShortBurst + 1.4 < time:seconds then rcs off.
            }
        }
        else if defined HSR {
            set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.03.
        }

        if not HSRJet {
            set turnTime to turnTime - 10.
            bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 42).
        }
        set CurrentVec to ship:facing:forevector.
        set LeftVector to -vCrs(up:vector,facing:forevector).

        when time:seconds - turnTime > 1.8 then {
            if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 if BoosterCore:thrust > 0 {
                BoosterCore:shutdown.
                set FuelDump to true.
            }
            else if FWD:thrust > 0 {
                for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
                set FuelDump to true.
            }
            wait 0.01.
            if FuelDump and LFBooster > LFBoosterFuelCutOff when vAng(facing:forevector, up:vector) < 64 and RSS or vAng(facing:forevector, up:vector) < 50 then {
                if SinglePartBooster BoosterCore:activate.
                else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
            }
        }
        
        when time:seconds - turnTime > 0.5 then {
            
            if HSRJet rcs off.

            set SteeringManager:maxstoppingtime to 4.
            lock SteeringVector to lookDirUp(CurrentVec * angleAxis((time:seconds - turnTime)*2, LeftVector), ApproachVector * angleAxis((time:seconds - turnTime)*2, LeftVector)).
            lock steering to SteeringVector.
        }
        when vAng(vxcl(vCrs(up:vector, vxcl(up:vector, BoosterCore:position - landingzone:position)),facing:forevector), BoosterCore:position - landingzone:position) < 25 then {
            if RadarAlt > 32000 {
                lock SteeringVector to lookDirUp(BoosterCore:position - landingzone:position, ApproachVector).
            }
        }


        until vang(facing:forevector, up:vector) < 50 or not HSRJet {
            SteeringCorrections().
            PollUpdate().
            SetBoosterActive().
            if time:seconds - turnTime > 5 rcs on.
            if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
            if LFBooster < LFBoosterFuelCutOff {
                if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 BoosterCore:shutdown.
                else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
            }
            wait 0.067.
        }
        HUDTEXT("Booster Coast Phase - Timewarp available", 15, 2, 20, green, false).
        set config:ipu to 1600.
        FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
        if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).

        
        set SteeringManager:yawtorquefactor to 0.1.
        set steeringManager:rollcontrolanglerange to 42.

        set SteeringManager:maxstoppingtime to 2.4.
        if RSS 
            set SteeringManager:maxstoppingtime to 4.2.

        when steeringManager:angleerror < 90 then
            set SteeringManager:yawtorquefactor to 0.3.

        until time:seconds - turnTime > 15 and steeringManager:angleerror < 45 {
            SteeringCorrections().
            PollUpdate().
            SetBoosterActive().
            rcs on.
            if kuniverse:timewarp:warp > 1 {set kuniverse:timewarp:warp to 1.}
            CheckFuel().
            wait 0.067.
        }
        set SteeringManager:yawtorquefactor to 0.6.
        set SteeringManager:maxstoppingtime to 2.
        if RSS 
            set SteeringManager:maxstoppingtime to 3.2.

        set switchTime to time:seconds.
        until time:seconds > switchTime + 0.5 {
            SteeringCorrections().
            rcs on.
            SetBoosterActive().
            PollUpdate().
            wait 0.067.
        }

        HUDTEXT("Starship will continue its orbit insertion..", 10, 2, 20, green, false).

        until time:seconds > switchTime + 2 {
            SteeringCorrections().
            rcs on.
            SetBoosterActive().
            PollUpdate().
            wait 0.067.
        }

        bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 15).
        FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 15).
        if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 15).
    }
    else {
        lock steering to facing:forevector.
        set rebooted to true.
    }
    PollUpdate().
    wait 0.05.

    if GfC and rebooted {
        setLandingZone().
        setTargetOLM().
        SteeringCorrections().
        if verticalSpeed < 0 set BoostBackComplete to true.
        if abs(LngError) > 3*BoosterGlideDistance set GfC to false.
        when not GfC then {
            if RadarAlt < 6000 {}
            else {
                set cAbort to true.
                set landingzone to offshoreSite.
                addons:tr:settarget(landingzone).
                NoGo:hide().
                if RadarAlt > 5000 {HUDTEXT("Booster offshore divert", 10, 2, 20, red, false).}
                set ApproachUPVector to (landingzone:position - body:position):normalized.
                set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
            }
        }
    } else if not GfC and rebooted {
        setLandingZone().
        setTargetOLM().
        SteeringCorrections().
        set landingzone to offshoreSite.
        addons:tr:settarget(landingzone).
        NoGo:hide().
        if ErrorVector:mag < BoosterGlideDistance {
            if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            addons:tr:settarget(landingzone).
        }
    }
    if rebooted {
        setTargetOLM().
        if not Bl3LndProf {
            set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.07.
        }
        if defined HSR {
            set BoosterReturnMass to BoosterReturnMass + HSR:mass.
            set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.03.
        }
    }

    if not (starship = "xxx") {
        list targets in tlist.
        for tgt in tlist {
            if tgt:name:contains(starship) {
                if not (devMode) {
                    //KUniverse:forceactive(vessel(starship)).
                }
                set StarshipExists to true.
            }
        }
    }
    else {
        if homeconnection:isconnected {
            if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                set starship to L["Ship Name"].
                if not (starship = "xxx") and not (devMode) {
                    //KUniverse:forceactive(vessel(starship)).
                }
                //else {
                    //print "Couldn't find vessel".
                    //wait 2.5.
                //}
            }
        }
    }
    lock GSVec to vxcl(up:vector,velocity:surface).

    //if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}

    set OneTime to true.


    if not fullAuto bGUI:show().
    when ((time:seconds > flipStartTime + 45 and RSS) or (time:seconds > flipStartTime + 55 and KSRSS)) or (time:seconds > flipStartTime + 40 and not (RSS or KSRSS)) then {
        if not fullAuto Go:hide().
        set NoGo:text to "<color=red>ABORT</color>".
        if not GfC and not fullAuto {
            NoGo:hide().
        }
    }

    if not TargetOLM = "False" when alt:radar < 42000 * Scale then if not TargetOLM = "False" {
        //hudtext("Loading Tower..",3,2,16,yellow,true).
        set Vessel(TargetOLM):loaddistance:landed:load to 61000*Scale.
        set Vessel(TargetOLM):loaddistance:prelaunch:load to 61000*Scale.
        set Vessel(TargetOLM):loaddistance:landed:unpack to 60000*Scale.
        set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 60000*Scale.
        when Vessel(TargetOLM):loaded then {
            set TgtLandingzone to landingzone.
            if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 set PadB to true.
            if PadB set TheTowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Vessel(TargetOLM):PARTSNAMED("OLIT.2")[0]:position).
            else set TheTowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
            //set TowerHeadDraw to vecDraw(BoosterCore:position,TowerHeadingVector,red,"Tower",2,true,0.2).
            if vAng(TheTowerHeadingVector, Vessel(TargetOLM):north:vector) < 52 set TowerHeading to "North".
            else if vAng(TheTowerHeadingVector, Vessel(TargetOLM):north:vector) > 128 set TowerHeading to "South".
            else if vAng(TheTowerHeadingVector, vCrs(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):north:vector)) < 42 set TowerHeading to "East".
            else set TowerHeading to "West".
            set dbactive to true.
            set Vessel(TargetOLM):loaddistance:landed:unpack to 2200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:landed:pack to 3250.
            wait 0.001.
            set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 2200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:prelaunch:pack to 3250.
            wait 0.001.
            set Vessel(TargetOLM):loaddistance:landed:load to 4200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:landed:unload to 5250.
            wait 0.001.
            set Vessel(TargetOLM):loaddistance:prelaunch:load to 4200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:prelaunch:unload to 5250.
            wait 0.001.
            //hudtext("Unloading Tower.",3,2,16,green,true).
        }
    }

    when altitude < 42000 * Scale then ActivateGridFins().

    until altitude < 40000 and not (RSS or KSRSS) or altitude < 73000 and RSS or altitude < 56000 and KSRSS {
        SteeringCorrections().
        rcs on.
        PollUpdate().
        CheckFuel().
        
        if abs(steeringmanager:angleerror) > 10 {
            SetBoosterActive().
            bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 60).
            FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 60).
            if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 60).
        }
        else if abs(steeringmanager:angleerror) < 0.25 and KUniverse:activevessel = ship {
            if TimeStabilized = "0" {
                set TimeStabilized to time:seconds.
                SetBoosterActive().
            }
            if time:seconds - TimeStabilized > 5 and OneTime { 
                //if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
                //SetStarshipActive().
                bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
                FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
                if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
                set TimeStabilized to 0.
                set OneTime to false.
            }
        }
        else {
            set TimeStabilized to 0.
        }
        if STOCK and altitude < 43000 {SetBoosterActive().}
        wait 0.05.
    }
    set steeringManager:rolltorquefactor to 1.
    set SteeringManager:yawtorquefactor to 1.
    when (RadarAlt < 69000 and RSS) or (RadarAlt < 35000 and not (RSS)) then {
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 1.}
    }
    if RSS 
        set SteeringManager:maxstoppingtime to 2.2.
    
    set steeringManager:rollcontrolanglerange to 15.
    set BoosterReturnMass to ship:mass.
    
    if (ErrorVector:mag < BoosterGlideDistance or ErrorVector:mag > 1.8*BoosterGlideDistance) and not GfC {
        if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
            latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
        else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
            latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
        else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
            latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
        else set landingzone to 
            latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
        addons:tr:settarget(landingzone).
    }
    
    SetBoosterActive().
    set SteeringManager:yawtorquefactor to 0.8.
    set steeringManager:rolltorquefactor to 0.8.

    
    lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
    
    set steeringManager:pitchpid:kd to 0.4.
    set steeringManager:yawpid:kd to 0.4.
    lock steering to SteeringVector.

    set maxRoll to 8.

    until alt:radar < 34000 and RSS or alt:radar < 26000 and KSRSS or alt:radar < 21000 {
        SteeringCorrections().
        if altitude > 33000 and RSS or altitude > 28000 and not (RSS) and abs(steeringManager:angleerror) > 1 {
            rcs on.
        }
        else {
            rcs off.
        }
        PollUpdate().
        SetBoosterActive().
        CheckFuel().
        wait 0.05.
    }
    set steeringManager:pitchpid:kd to 0.16*Scale.
    set steeringManager:yawpid:kd to 0.18*Scale.
    set maxRoll to 6.
    
    bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
    FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
    if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).


    lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-BoosterGlideFactor*0.8*Scale*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
    when alt:radar < 24000 and RSS or 18000 then lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
    when LngError > -BoosterGlideDistance*0.24 then { 
        if not LandingBurnStarted lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-(0.75/Scale^0.7)*BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
        when LngError > -50*Scale then {
            if not LandingBurnStarted lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-(0.8/Scale^0.6)*BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
            when LngError > 12*Scale then {
                if not LandingBurnStarted lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-0.8*BoosterGlideFactor*Scale*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
            }
        }
    }
    
    lock PositionError to vxcl(up:vector, BoosterCore:position - landingzone:position).


    lock steering to SteeringVector.
    unlock SteerVec1.
    unlock SteerVec2.

    when RadarAlt < 24000 then {
        set steeringManager:rolltorquefactor to 1.
        when RadarAlt < 8600*(Scale^0.75) then {
            
            if not (TargetOLM = "false") {
                if PadB {
                    when Vessel(TargetOLM):distance < 2000 then {
                        if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 set TowerRotationVector to vxcl(up:vector, Vessel(TargetOLM):partsnamed("OLM.B2")[0]:position - Vessel(TargetOLM):partsnamed("OLIT.2")[0]:position).
                        if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 lock PositionError to vxcl(up:vector, BoosterCore:position - Vessel(TargetOLM):partstitled("OLM.B2")[0]:position).
                        if vAng(TowerRotationVector,PositionError) > 42 set HighIncl to true.
                        if not RSS {sendMessage(Vessel(TargetOLM), "MechazillaHeight,"+ 3*Scale + ",0.5").}
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position)):mag.
                    }
                    when Vessel(TargetOLM):distance < 1800 then {
                        set Vessel(TargetOLM):loaddistance:landed:unpack to 1500.
                        set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 1500.
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position)):mag.
                    }
                }
                else {
                    when Vessel(TargetOLM):distance < 2000 then {
                        set TowerRotationVector to vxcl(up:vector, Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position - Vessel(TargetOLM):partstitled("Starship Orbital Launch Integration Tower Base")[0]:position).
                        lock PositionError to vxcl(up:vector, BoosterCore:position - Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position).
                        if vAng(TowerRotationVector,PositionError) > 42 set HighIncl to true.
                        if not RSS {sendMessage(Vessel(TargetOLM), "MechazillaHeight,"+ 3*Scale + ",0.5").}
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position)):mag.
                    }
                    when Vessel(TargetOLM):distance < 1800 then {
                        set Vessel(TargetOLM):loaddistance:landed:unpack to 1500.
                        set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 1500.
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position)):mag.
                    }
                }
            }
        }
    }
    
    
    set once to false.
    until CatchIgnitionCheck() {
        SteeringCorrections().
        if kuniverse:timewarp:warp > 0 {
            set once to true.
        }
        if alt:radar < 6000 and once {
            set kuniverse:timewarp:warp to 0.
            set once to false.
        } else if kuniverse:timewarp:warp > 1 
            set kuniverse:timewarp:warp to 1.
        if altitude > 26000 and RSS or altitude > 20000 and not (RSS) and abs(steeringManager:angleerror) > 1 {
            rcs on.
        }
        else {
            rcs off.
        }
        PollUpdate().
        SetBoosterActive().
        CheckFuel().
        if config:ipu < 1800   set config:ipu to 1800.
        wait 0.05.
    }
    LandingGuidance().
    CatchGuidanceInit().
    wait 0.
    set cgOffset to CatchPos - landingzone:position - MZHeight*up:vector.
    set MidShutdownSpeed to cgVGate.
    when true then { CatchGuidance(cgOffset). return cgActive. }
    lock steering to CatchSteer.
    lock throttle to CatchThrot.
    set config:ipu to 2000.
    set fastSticks to false.

    set steeringManager:pitchts to 1.75.
    set steeringManager:yawts to 1.75.
    set SteeringManager:rollts to 3.2.
    set steeringManager:pitchpid:kd to 0.25.
    set steeringManager:yawpid:kd to 0.4.


    if BoosterSingleEngines {
        for gimbalEng in BoosterSingleEnginesRC {
            if gimbalEng:hassuffix("activate") gimbalEng:getmodule("ModuleGimbal"):SetField("gimbal limit", 32).
        }
    }

    if not GfC {
        set LandSomewhereElse to true.
    } 

    if not BoosterSingleEngines {
        until BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Center Three" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Raptor_3_Core" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Core" {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
            wait 0.01.
        }
    }

    set LandingBurnTime to time:seconds.
    if not BoosterSingleEngines MidGimbMod:doaction("free gimbal", true).
    if not BoosterSingleEngines and Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
    if not BoosterSingleEngines CtrGimbMod:doaction("free gimbal", true).

    if BoosterSingleEngines {
        set x to 1.
        until x > 3 {
            if BoosterSingleEnginesRC[x-1]:hassuffix("activate") if random() < LBIgnC/100 {
                BoosterSingleEnginesRC[x-1]:activate.
                set BoosterSingleEnginesRC[x-1]:gimbal:lock to false.
                BoosterSingleEnginesRC[x-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 60).
            } 
            set x to x + 1.
        }
        set startNumber to 3.
        when time:seconds - LandingBurnTime > 0.1 then {
            set x to 1.
            for eng in BoosterSingleEnginesRC {
                if (x = 4 or x = 6 or x = 8 or x = 10 or x = 12) and eng:hassuffix("activate") {
                    if random() < LBIgnM/100 eng:activate.
                    set eng:gimbal:lock to false.
                }
                if x = 12 set startNumber to 8.
                set x to x + 1.
            }
            wait 0.
            set LandingBurnStarted to true.
            when time:seconds - LandingBurnTime > 0.6 and startNumber = 8 then {
                set x to 1.
                for eng in BoosterSingleEnginesRC {
                    if (x = 5 or x = 7 or x = 9 or x = 11 or x = 13) and eng:hassuffix("activate") {
                        if random() < 0.98*LBIgnM/100 eng:activate.
                        set eng:gimbal:lock to false.
                    }
                    set x to x + 1.
                }
                when time:seconds - LandingBurnTime > 0.8 then
                    set LandingBurnEC to true.
                set GoForCatch to true.
            }
        }
    }
    else {
        when time:seconds - LandingBurnTime > 0.3 then {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
            wait 0.
            if Block3Cluster BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
            set GoForCatch to true.
        }
        set LandingBurnStarted to true.
    }
    

    hudtext(throttle, 3, 2, 10, white, false).

    when velocity:surface:mag < 360 or ErrorVector:mag < 0.5 * BoosterHeight or LngError < 0 or RadarAlt < 1000 then {
        wait 0.
        if vAng(-OffsetPosVec,TheTowerHeadingVector) > 24 set fastSticks to true.
    }

    PollUpdate().



    HUDTEXT("Performing Landing Burn..", 3, 2, 20, green, false).

    if GfC when not Gfc then set cAbort to true.

    if not offshoreDivert when cAbort then {
        set GoForCatch to false.
        set cgActive to false.
        if cgLogT0 >= 0 cgLogEv("ABORT, guidance stopped: " + cgLogState()).
        if not BoosterLanded and (RadarAlt > 5 or PositionError:mag > 10) {
            HUDTEXT("Abort! Landing somewhere else..", 10, 2, 20, red, false).
            set abortTime to time:seconds.
            set LandSomewhereElse to true.
            lock RadarAlt to alt:radar - RadarAltOffset.
            set LZchange to true.
            wait 0.
            when addons:tr:hasimpact then set landingzone to latlng(addons:tr:IMPACTPOS:lat-0.005/(Scale^5),addons:tr:impactpos:lng+0.002/(Scale^5)).
            set LZchange to false.
            wait 0.
            addons:tr:settarget(landingzone).
            lock SteeringVector to lookDirUp(2*up:vector - 0.007*ErrorVector - 0.03 * velocity:surface, facing:topvector).
            lock steering to SteeringVector.
            lock throttle to CatchThrot.
            when time:seconds > abortTime + 4 then {
                if RSS {
                    lock SteeringVector to lookdirup(up:vector - 0.033 * velocity:surface - 0.002 * ErrorVector, facing:topvector).
                }
                else if KSRSS {
                    lock SteeringVector to lookdirup(up:vector - 0.03 * velocity:surface - 0.001 * ErrorVector, facing:topvector).
                }
                else {
                    lock SteeringVector to lookdirup(up:vector - 0.04 * velocity:surface - 0.0003 * ErrorVector, facing:topvector).
                }
                lock steering to SteeringVector.
            }
            if Vessel(TargetOLM):distance < 2000 sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,24,95,true").
        }
    }

    if (ErrorVector:mag > 4 * BoosterHeight and RadarAlt < 1000) or (ErrorVector:mag > 6 * BoosterHeight and RadarAlt > 1000) and not HSRJet and GfC and not cAbort {
        HUDTEXT("Mechazilla out of range..", 10, 2, 20, red, false).
        HUDTEXT("Abort! Landing somewhere else..", 10, 2, 20, red, false).
        set cAbort to true.
        lock steering to retrograde.
        when airspeed < 30 then lock steering to up.
    }

    if (abs(LngError - LngCtrlPID:setpoint) > 69 * Scale or abs(LatError) > 10) and not GfC and not cAbort {
        set LZchange to true.
        wait 0.
        set landingzone to latlng(addons:tr:IMPACTPOS:lat-0.005,addons:tr:impactpos:lng+0.002).
        set LZchange to false.
        wait 0.
        set LandSomewhereElse to true.
        if highSplash lock RadarAlt to alt:radar - RadarAltOffset - MZHeight.
        else lock RadarAlt to alt:radar - RadarAltOffset.
        addons:tr:settarget(landingzone).
    }

    if not GfC and abs(alt:radar - RadarAlt) > 5*Scale and not offshoreDivert when RadarAlt < 5*BoosterHeight then 
            lock RadarAlt to alt:radar - RadarAltOffset.

    when RadarAlt < 1800 then set LngCtrlPID:setpoint to 10*Scale.

    when airspeed < 18 then for finGrid in Gridfins finGrid:getmodule("ModuleControlSurface"):SetField("authority limiter", 0).

    when RadarAlt < 2000 and not (LandSomewhereElse) then {
        set steeringManager:maxstoppingtime to 1.5.
        if not (TargetOLM = "false") and TowerExists {
            //setTowerHeadingVector().
            PollUpdate().
            addons:tr:settarget(landingzone).
            if GfC when Vessel(TargetOLM):distance < 2200 and Vessel(TargetOLM):loaded then {
                PollUpdate().
                if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 set PadB to true.
                if PadB {
                    set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position)):mag.
                    set TowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Vessel(TargetOLM):PARTSNAMED("OLIT.2")[0]:position)*angleAxis(-3.8,up:vector).
                    if BoosterType:contains("Block3") {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - LiftingPointToGridFinDist - 2.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - LiftingPointToGridFinDist + 0.2.
                    }
                    else {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - LiftingPointToGridFinDist - 3.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - LiftingPointToGridFinDist - 2.1.
                    }
                }
                else {
                    set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position)):mag.
                    set TowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
                    if BoosterType:contains("Block3") {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - LiftingPointToGridFinDist - 2.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - LiftingPointToGridFinDist - 1.5.
                    }
                    else {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - LiftingPointToGridFinDist - 3.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - LiftingPointToGridFinDist - 2.1.
                    }
                }
                sendMessage(Vessel(TargetOLM), ("RetractSQD")).
                set CatchZone to landingzone:position - 5*Scale*TowerHeadingVector:normalized.
                set landingzone to latlng(ship:body:geopositionof(CatchZone):lat,ship:body:geopositionof(CatchZone):lng).
                addons:tr:settarget(landingzone).

                when Vessel(TargetOLM):distance < 1000 then {sendMessage(Vessel(TargetOLM), ("RetractSQD")).}

                when vxcl(up:vector, landingzone:position - BoosterCore:position):mag < BoosterHeight*5 and RadarAlt < 8 * BoosterHeight then {
                    if RSS {
                        sendMessage(Vessel(TargetOLM), ("MechazillaArms,8.4,16,75,true")).
                    } else {
                        sendMessage(Vessel(TargetOLM), ("MechazillaArms,8.4,12,75,true")).
                    }
                    sendMessage(Vessel(TargetOLM), "MechazillaStabilizers,0").
                    sendMessage(Vessel(TargetOLM), ("RetractSQD")).
                    when RadarAlt < 3.4 * BoosterHeight then {
                        sendMessage(Vessel(TargetOLM), "LandingDeluge").
                        NoGo:hide().
                        set steeringManager:rollcontrolanglerange to 32.
                        set steeringManager:rolltorquefactor to 1.6.
                        when RadarAlt < 1.2 * BoosterHeight then {
                            set steeringManager:rolltorquefactor to 2.2.
                            when RadarAlt < 0.5*BoosterHeight then {
                                when RadarAlt < 0.12*BoosterHeight then {
                                    when RadarAlt < 0.02*BoosterHeight then {
                                        sendMessage(Vessel(TargetOLM), ("MechazillaArms," + round(BoosterRot, 1) + ",10,24,false")).
                                        sendMessage(Vessel(TargetOLM), ("CloseArms")).
                                    }
                                }
                                if GridfinLength = 4 {
                                    for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy angle", 10).
                                    Gridfins[1]:getmodule("ModuleControlSurface"):SetField("deploy direction", false). Gridfins[3]:getmodule("ModuleControlSurface"):SetField("deploy direction", false).
                                    Gridfins[0]:getmodule("ModuleControlSurface"):SetField("deploy direction", true). Gridfins[2]:getmodule("ModuleControlSurface"):SetField("deploy direction", true).
                                    for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy", true).
                                }
                            }
                        }
                    }
                    set SentTime to time:seconds.
                    when RadarAlt < 6 * BoosterHeight and RadarAlt > 0.03*BoosterHeight then {
                        if not BoosterLanded {
                            set ArmAngle to ClosingAngle().
                            set BoosterRot to GetBoosterRotation().
                        
                            if SentTime + max(0.2,RadarRatio/4) < time:seconds {
                                if RadarAlt > 0.03*BoosterHeight sendMessage(Vessel(TargetOLM), ("MechazillaArms," + round(BoosterRot, 1) + ",10," + ArmAngle + ",true")).
                                set SentTime to time:seconds.
                            }
                        }
                        wait 0.
                        if not BoosterLanded and RadarAlt > 0.03*BoosterHeight return true.
                        else return false.
                    }
                }
            }
        }
    }

    when airspeed < MidShutdownSpeed + 6 then { 
        set MiddleEnginesShutdown to true.
        set MidShutSpeed to airspeed.
        set ShutdownTime to time:seconds.

        if ErrorVector:mag > 2.4 * BoosterHeight and GfC and not cAbort {
            HUDTEXT("Mechazilla out of range..", 10, 2, 20, red, false).
            HUDTEXT("Abort! Landing somewhere else..", 10, 2, 20, red, false).
            set cAbort to true.
            lock steering to retrograde.
            when airspeed < 30 then lock steering to lookDirUp(up:vector - GSVec*0.1,facing:topvector).
        }


        if BoosterSingleEngines {
            if BoosterType:contains("Block3") {
                if not CounterEngine {
                    if BoosterSingleEnginesRC[4]:hassuffix("activate") {BoosterSingleEnginesRC[4]:shutdown. set BoosterSingleEnginesRC[4]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[6]:hassuffix("activate") {BoosterSingleEnginesRC[6]:shutdown. set BoosterSingleEnginesRC[6]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[9]:hassuffix("activate") {BoosterSingleEnginesRC[9]:shutdown. set BoosterSingleEnginesRC[9]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[11]:hassuffix("activate") {BoosterSingleEnginesRC[11]:shutdown. set BoosterSingleEnginesRC[11]:gimbal:lock to true.}
                    wait 0.
                    if BoosterSingleEnginesRC[3]:hassuffix("activate") {BoosterSingleEnginesRC[3]:shutdown. set BoosterSingleEnginesRC[3]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[7]:hassuffix("activate") {BoosterSingleEnginesRC[7]:shutdown. set BoosterSingleEnginesRC[7]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[8]:hassuffix("activate") {BoosterSingleEnginesRC[8]:shutdown. set BoosterSingleEnginesRC[8]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[12]:hassuffix("activate") {BoosterSingleEnginesRC[12]:shutdown. set BoosterSingleEnginesRC[12]:gimbal:lock to true.}
                    when time:seconds > ShutdownTime + 3 and airspeed < 5*Scale or verticalSpeed > -4*Scale then {
                        if BoosterSingleEnginesRC[5]:hassuffix("activate") {BoosterSingleEnginesRC[5]:shutdown. set BoosterSingleEnginesRC[5]:gimbal:lock to true.}
                        if BoosterSingleEnginesRC[10]:hassuffix("activate") {BoosterSingleEnginesRC[10]:shutdown. set BoosterSingleEnginesRC[10]:gimbal:lock to true.}
                        set downToThree to true.
                    }
                }
                else {
                    if ctr0fail {
                        if BoosterSingleEnginesRC[3]:hassuffix("activate") and BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[3]:thrust > 42*Scale and BoosterSingleEnginesRC[6]:thrust > 42*Scale and BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(3,6,10).}
                        else if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") and BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale and BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(5,9,12).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[8]:hassuffix("activate") and BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[8]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(4,8,11).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[7]:hassuffix("activate") and BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[7]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(4,7,11).}
                    }
                    if ctr1fail {
                        if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[8]:hassuffix("activate") and BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[8]:thrust > 42*Scale and BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(5,8,12).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[6]:thrust > 42*Scale and BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(4,6,10).}
                        else if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[7]:hassuffix("activate") and BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[7]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(5,7,11).}
                        else if BoosterSingleEnginesRC[3]:hassuffix("activate") and BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") {if BoosterSingleEnginesRC[3]:thrust > 42*Scale and BoosterSingleEnginesRC[6]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale set MidEngCfg to list(3,6,9).}
                    }
                    if ctr2fail {
                        if BoosterSingleEnginesRC[3]:hassuffix("activate") and BoosterSingleEnginesRC[7]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[3]:thrust > 42*Scale and BoosterSingleEnginesRC[7]:thrust > 42*Scale and BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(3,7,10).}
                        else if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") and BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(5,9,11).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[8]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[8]:thrust > 42*Scale and BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(4,8,10).}
                        else if BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") and BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[6]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale and BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(6,9,12).}
                    }
                }
            } else if Bl3LndProf {
                if not CounterEngine {
                    if BoosterSingleEnginesRC[3]:hassuffix("activate") {BoosterSingleEnginesRC[3]:shutdown. set BoosterSingleEnginesRC[3]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[5]:hassuffix("activate") {BoosterSingleEnginesRC[5]:shutdown. set BoosterSingleEnginesRC[5]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[8]:hassuffix("activate") {BoosterSingleEnginesRC[8]:shutdown. set BoosterSingleEnginesRC[8]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[11]:hassuffix("activate") {BoosterSingleEnginesRC[11]:shutdown. set BoosterSingleEnginesRC[11]:gimbal:lock to true.}
                    wait 0.
                    if BoosterSingleEnginesRC[4]:hassuffix("activate") {BoosterSingleEnginesRC[4]:shutdown. set BoosterSingleEnginesRC[4]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[7]:hassuffix("activate") {BoosterSingleEnginesRC[7]:shutdown. set BoosterSingleEnginesRC[7]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[9]:hassuffix("activate") {BoosterSingleEnginesRC[9]:shutdown. set BoosterSingleEnginesRC[9]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[12]:hassuffix("activate") {BoosterSingleEnginesRC[12]:shutdown. set BoosterSingleEnginesRC[12]:gimbal:lock to true.}
                    when time:seconds > ShutdownTime + 3 and airspeed < 5*Scale or verticalSpeed > -4*Scale then {
                        if BoosterSingleEnginesRC[6]:hassuffix("activate") {BoosterSingleEnginesRC[6]:shutdown. set BoosterSingleEnginesRC[6]:gimbal:lock to true.}
                        if BoosterSingleEnginesRC[10]:hassuffix("activate") {BoosterSingleEnginesRC[10]:shutdown. set BoosterSingleEnginesRC[10]:gimbal:lock to true.}
                        set downToThree to true.
                    }
                }
                else {
                    if ctr0fail {
                        if BoosterSingleEnginesRC[3]:hassuffix("activate") and BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[3]:thrust > 42*Scale and BoosterSingleEnginesRC[6]:thrust > 42*Scale and BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(3,6,10).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[8]:hassuffix("activate") and BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[8]:thrust > 42*Scale and BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(4,8,12).}
                        else if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") and BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale and BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(5,9,12).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[7]:hassuffix("activate") and BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[7]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(4,7,11).}
                    }
                    if ctr1fail {
                        if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[8]:hassuffix("activate") and BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[8]:thrust > 42*Scale and BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(5,8,12).}
                        else if BoosterSingleEnginesRC[3]:hassuffix("activate") and BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") {if BoosterSingleEnginesRC[3]:thrust > 42*Scale and BoosterSingleEnginesRC[6]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale set MidEngCfg to list(3,6,9).}
                        else if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[7]:hassuffix("activate") and BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[7]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(5,7,11).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[7]:thrust > 42*Scale and BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(4,7,10).}
                    }
                    if ctr2fail {
                        if BoosterSingleEnginesRC[5]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") and BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(5,9,11).}
                        else if BoosterSingleEnginesRC[3]:hassuffix("activate") and BoosterSingleEnginesRC[7]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[3]:thrust > 42*Scale and BoosterSingleEnginesRC[7]:thrust > 42*Scale and BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(3,7,10).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") and BoosterSingleEnginesRC[8]:hassuffix("activate") and BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale and BoosterSingleEnginesRC[8]:thrust > 42*Scale and BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(4,8,11).}
                        else if BoosterSingleEnginesRC[6]:hassuffix("activate") and BoosterSingleEnginesRC[9]:hassuffix("activate") and BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[6]:thrust > 42*Scale and BoosterSingleEnginesRC[9]:thrust > 42*Scale and BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(6,9,12).}
                    }
                }
            } else {
                if not CounterEngine {
                    if BoosterSingleEnginesRC[3]:hassuffix("activate") {BoosterSingleEnginesRC[3]:shutdown. set BoosterSingleEnginesRC[3]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[5]:hassuffix("activate") {BoosterSingleEnginesRC[5]:shutdown. set BoosterSingleEnginesRC[5]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[6]:hassuffix("activate") {BoosterSingleEnginesRC[6]:shutdown. set BoosterSingleEnginesRC[6]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[8]:hassuffix("activate") {BoosterSingleEnginesRC[8]:shutdown. set BoosterSingleEnginesRC[8]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[10]:hassuffix("activate") {BoosterSingleEnginesRC[10]:shutdown. set BoosterSingleEnginesRC[10]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[11]:hassuffix("activate") {BoosterSingleEnginesRC[11]:shutdown. set BoosterSingleEnginesRC[11]:gimbal:lock to true.}
                    wait 0.
                    if BoosterSingleEnginesRC[4]:hassuffix("activate") {BoosterSingleEnginesRC[4]:shutdown. set BoosterSingleEnginesRC[4]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[7]:hassuffix("activate") {BoosterSingleEnginesRC[7]:shutdown. set BoosterSingleEnginesRC[7]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[9]:hassuffix("activate") {BoosterSingleEnginesRC[9]:shutdown. set BoosterSingleEnginesRC[9]:gimbal:lock to true.}
                    if BoosterSingleEnginesRC[12]:hassuffix("activate") {BoosterSingleEnginesRC[12]:shutdown. set BoosterSingleEnginesRC[12]:gimbal:lock to true.}
                }
                else {
                    if ctr0fail {
                        if BoosterSingleEnginesRC[3]:hassuffix("activate") {if BoosterSingleEnginesRC[3]:thrust > 42*Scale set MidEngCfg to list(3).}
                        else if BoosterSingleEnginesRC[4]:hassuffix("activate") {if BoosterSingleEnginesRC[4]:thrust > 42*Scale set MidEngCfg to list(4).}
                        else if BoosterSingleEnginesRC[12]:hassuffix("activate") {if BoosterSingleEnginesRC[12]:thrust > 42*Scale set MidEngCfg to list(12).}
                    }
                    if ctr1fail {
                        if BoosterSingleEnginesRC[6]:hassuffix("activate") {if BoosterSingleEnginesRC[6]:thrust > 42*Scale set MidEngCfg to list(6).}
                        else if BoosterSingleEnginesRC[7]:hassuffix("activate") {if BoosterSingleEnginesRC[7]:thrust > 42*Scale set MidEngCfg to list(7).}
                        else if BoosterSingleEnginesRC[5]:hassuffix("activate") {if BoosterSingleEnginesRC[5]:thrust > 42*Scale set MidEngCfg to list(5).}
                    }
                    if ctr2fail {
                        if BoosterSingleEnginesRC[10]:hassuffix("activate") {if BoosterSingleEnginesRC[10]:thrust > 42*Scale set MidEngCfg to list(10).}
                        else if BoosterSingleEnginesRC[9]:hassuffix("activate") {if BoosterSingleEnginesRC[9]:thrust > 42*Scale set MidEngCfg to list(9).}
                        else if BoosterSingleEnginesRC[11]:hassuffix("activate") {if BoosterSingleEnginesRC[11]:thrust > 42*Scale set MidEngCfg to list(11).}
                    }
                }
            }
            if CounterEngine {
                local engCounter is 0.
                for midShutdownEngine in BoosterSingleEnginesRC {
                    if midShutdownEngine:hassuffix("activate") and not MidEngCfg:contains(engCounter) {
                        midShutdownEngine:shutdown.
                        set midShutdownEngine:gimbal:lock to true.
                    }
                    set engCounter to engCounter + 1.
                }
                when time:seconds > ShutdownTime + 3 and airspeed < 5*Scale or verticalSpeed > -4*Scale then {
                    for midEng in MidEngCfg {
                        if BoosterSingleEnginesRC[midEng]:hassuffix("activate") {
                            BoosterSingleEnginesRC[midEng]:shutdown.
                            set BoosterSingleEnginesRC[midEng]:gimbal:lock to true.
                        }
                    }
                    set downToThree to true.
                }
            }
        }
        else {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
            MidGimbMod:doaction("lock gimbal", true).
            if Block3Cluster { 
                when time:seconds > ShutdownTime + 3 and airspeed < 3*Scale or verticalSpeed > -2*Scale or not Bl3LndProf then {
                    set downToThree to true.
                    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                    Mid2GimbMod:doaction("lock gimbal", true).
                }
            } else 
                set downToThree to true.
        }
        when airspeed < 10 then set EC to false.
    }


    if landingzone:hassuffix("distance") {}
    else {
        HUDTEXT("Landingzone Problem", 10, 2, 20, red, false).
        set landingzone to ship:geoposition.
    }


    until (verticalspeed > CatchVS - 0.5 and RadarAlt < 5) or (verticalspeed > -0.2 and RadarAlt < 100*Scale) or hover {
        SteeringCorrections().
        if GfC and not offshoreDivert and not LZchange {if landingzone:distance < 1500 and Vessel(TargetOLM):loaded {
            if PadB set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - BoosterCore:position).
            else set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - BoosterCore:position).
        } else set RollVector to -TowerRotationVector. }
        set LandingVector to LandingGuidance().
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        PollUpdate().
        SetBoosterActive().

        if random() < ifIgn/100 and BoosterSingleEngines and not TFinstalled {
            set failedEngNr to 1+floor(random()*12).
            if BoosterSingleEnginesRC[failedEngNr-1]:hassuffix("activate") BoosterSingleEnginesRC[failedEngNr-1]:shutdown.
            if MiddleEnginesShutdown and RadarAlt > 8*Scale and airspeed > 8
                if failedEngNr = 1 {
                    if BoosterSingleEnginesRC[3]:hassuffix("activate") {
                            BoosterSingleEnginesRC[3]:activate.
                            set BoosterSingleEnginesRC[3]:gimbal:lock to false.
                            if not BoosterType:contains("Block3") BoosterSingleEnginesRC[3]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                        }
                    }
                else if failedEngNr = 2 {
                    if BoosterSingleEnginesRC[6]:hassuffix("activate") {
                            BoosterSingleEnginesRC[6]:activate.
                            set BoosterSingleEnginesRC[6]:gimbal:lock to false.
                            if not BoosterType:contains("Block3") BoosterSingleEnginesRC[6]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                        }
                    }
                else if failedEngNr = 3 {
                    if BoosterSingleEnginesRC[10]:hassuffix("activate") {
                            BoosterSingleEnginesRC[10]:activate.
                            set BoosterSingleEnginesRC[10]:gimbal:lock to false.
                            if not BoosterType:contains("Block3") BoosterSingleEnginesRC[10]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                        }
                    }
        } 

        //set drawRoV to vecDraw(BoosterCore:position,RollVector,yellow,"RollVec",2,true,0.05).
        //if GfC and not offshoreDivert if landingzone:distance < 1500 set drawMZPos to vecDraw(Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position,up:vector,red,"RollVec",30,true,0.004).
        //if GfC and not offshoreDivert if landingzone:distance < 1500 set drawMZPos2 to vecDraw(Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position,-up:vector,red,"RollVec",30,true,0.004).

        if config:ipu < 2000   set config:ipu to 2000.
        wait 0.05.
    }
    when PositionError:mag > 0.5*BoosterHeight or RadarAlt < -1.3*Scale then set cAbort to true.


    until ((ship:status = "LANDED" or ship:status = "SPLASHED") and verticalspeed > -0.1) or (RadarAlt < -1) or (verticalSpeed > -0.3 and RadarAlt < 1) {
        clearScreen.
        print "slowly lowering down booster..".
        if GfC and not offshoreDivert {
            if PadB set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - BoosterCore:position).
            else set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - BoosterCore:position).
        }
        set LandingVector to LandingGuidance().
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        if not rcs rcs on.
        SteeringCorrections().
        SetBoosterActive().
        if config:ipu < 2000   set config:ipu to 2000.
        wait 0.05.
    }

    set cgActive to false.
    if cgLogT0 >= 0 cgLogEv("guidance end (landing loop exit): " + cgLogState() + ", phase " + cgPhase + ", hover " + hover).
    set RollVector to facing:topvector.
    lock steering to lookDirUp(up:vector, RollVector).
    set minThrottle to 0.33/(Scale^0.7).
    set throttleTime to time:seconds.
    set startThrottle to max(minThrottle,throttle).
    clearScreen.
    print ship:control:pilotmainthrottle.
    if not RSS lock throttle to max(startThrottle - (time:seconds-throttleTime)/4,0.4).
    else lock throttle to max(startThrottle - (time:seconds-throttleTime)/6,0.2).
    wait 0.
    when vAng(up:vector,facing:forevector) < 0.5 and angularVel:mag < 0.01 and (time:seconds-throttleTime) > 2 and verticalSpeed > -0.4 then  {
        if not RSS lock throttle to 0.4 - (time:seconds-throttleTime)/4.
        else lock throttle to 0.2 - (time:seconds-throttleTime)/6.
    }
    if cAbort lock throttle to LandingThrottle().
    until (ship:control:pilotmainthrottle < 0.2 and vAng(up:vector,facing:forevector) < 0.6 and angularVel:mag < 0.01 and verticalSpeed > -0.5) or vAng(up:vector, facing:forevector) > 42 or (angularVel:mag < 0.02 and ship:control:pilotmainthrottle < 0.04 and verticalSpeed > -0.5) {
        clearScreen.
        print ship:control:pilotmainthrottle.
        print angularVel:mag.
        wait 0.1.
    }
    wait 0.3.



    if GfC {
        set ship:control:translation to v(0, 0, 0).
        unlock steering.
        lock throttle to 0.
        set ship:control:pilotmainthrottle to 0.
        rcs off.
        clearscreen.
        print "Booster Landed!".
        set BoosterLanded to true.
        wait 0.01.
        if BoosterEngines[0]:hasphysics and not BoosterSingleEngines {BoosterEngines[0]:shutdown.}
        else for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:shutdown.
        wait 0.5.
        sendMessage(Vessel(TargetOLM), "RetractMechazillaRails").
    } else if not GfC {
        lock throttle to 0.
        rcs on.
        set ship:control:pilotmainthrottle to 0.
        if not cAbort set ship:control:pitch to 1.
        wait 5.
        set ship:control:translation to v(0, 0, 0).
        unlock steering.
        rcs off.
        clearscreen.
        print "Booster Landed!".
        set BoosterLanded to true.
        wait 0.01.
        set ship:control:pitch to 0.
        if BoosterEngines[0]:hasphysics and not BoosterSingleEngines {BoosterEngines[0]:shutdown.}
        else for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:shutdown.
    }
    set config:ipu to 1000.
    bGUI:hide().
    
    set LandingTime to time:seconds.
    
    SetLoadDistances("default").
    unlock PositionError.

    DeactivateGridFins().
    if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
    if not BoosterSingleEngines CtrGimbMod:doaction("lock gimbal", true).
    CheckFuel().

    when time:seconds > LandingTime + 3 then {
        if SinglePartBooster BoosterCore:activate.
        else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
    }

    if not (LandSomewhereElse) {
        if not (TargetOLM = "false") {
            if RSS {
                HUDTEXT("Booster Landing Confirmed!", 10, 2, 20, green, false).
            }
            else {
                HUDTEXT("Booster Landing Confirmed! Stand by for Mechazilla operation..", 30, 2, 20, green, false).
            }
            set TowerReset to false.
            set RollAngleExceeded to false.
            if not (RSS) {
                //BoosterEngines[0]:getmodule("ModuleDockingNode"):SETFIELD("docking acquire force", 200).
                //sendMessage(Vessel(TargetOLM), "DockingForce,200").
            }
            print "Tower Operation in Progress..".
            sendMessage(Vessel(TargetOLM), "RetractMechazillaRails").
            
            when time:seconds > LandingTime + 4 then {
                if BoosterSingleEngines {
                    for eng in BoosterSingleEnginesRC {
                        eng:shutdown.
                        set eng:gimbal:lock to true.
                        eng:getmodule("ModuleGimbal"):SetField("gimbal limit", 50).
                        if not BoosterType:contains("Block3") if eng:getmodule("ModuleSEPRaptor"):GetField("actuate out") = true
                            eng:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", false).
                    }
                }

                lock RadarAlt to alt:radar - RadarAltOffset * 0.6.
                
                        for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("authority limiter", 15).
                        for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy angle", 0).
                        if GridfinLength = 4 {
                            Gridfins[1]:getmodule("ModuleControlSurface"):SetField("deploy direction", false). Gridfins[3]:getmodule("ModuleControlSurface"):SetField("deploy direction", false).
                            Gridfins[0]:getmodule("ModuleControlSurface"):SetField("deploy direction", true). Gridfins[2]:getmodule("ModuleControlSurface"):SetField("deploy direction", true).
                        }
                        for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy", false).
            }

        }
        else {
            print "Booster has been secured".
            HUDTEXT("Booster may now be recovered!", 10, 2, 20, green, false).
        }
    }
    else {
        print "Booster has touched down somewhere".
        HUDTEXT("Booster may now be recovered!", 10, 2, 20, green, false).
    }

    unlock throttle.
    //if BoosterCore:getmodule("ModuleSepPartSwitchAction"):getfield("current decouple system") = "Decoupler" {
    //    BoosterCore:getmodule("ModuleSepPartSwitchAction"):DoAction("next decouple system", true).
    //}
    until time:seconds - LandingTime > 6 and LFBooster < 5 {
        CheckFuel().
        clearScreen.
        print "LF onboard: " + round(LFBooster).
        wait 0.3.
    }

    if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 BoosterCore:shutdown.
    else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).

    HUDTEXT("Booster may now be recovered!", 10, 2, 20, green, false).
    clearscreen.
    print "Booster may now be recovered!".
    set Idle to true.


    function ClosingAngle {
        set EarlyAngle to (5/(1+constant:e^(-2.5*((RadarRatio) - 4.5)))) + 3.
        set MidAngle to (8/(1+constant:e^(-7*((RadarRatio) - 2)))) + 3.
        set LateAngle to (1/(1+constant:e^(-7*((RadarRatio) - 0.3)))).

        set angle to LateAngle*MidAngle*EarlyAngle.
        if BoosterLanded set angle to 0.
        return round(angle,2).
    }

}



FUNCTION SteeringCorrections {
    if KUniverse:activevessel = ship {
        set addons:tr:descentmodes to list(true, true, true, true).
        set addons:tr:descentgrades to list(true, true, true, true).
        set addons:tr:descentangles to list(180, 180, 180, 180).
        if not addons:tr:hastarget {
            ADDONS:TR:SETTARGET(landingzone).
        }
        if altitude > LandingBurnAlt * 2 and KUniverse:activevessel = vessel(ship:name) and not cAbort {
            set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
        } 
        else if altitude > LandingBurnAlt * 2 and KUniverse:activevessel = vessel(ship:name) and cAbort {
            set ApproachVector to vxcl(up:vector, landingzone:position + ship:position):normalized.
        }
        if addons:tr:hasimpact {
            set ErrorVector to ADDONS:TR:IMPACTPOS:POSITION - landingzone:POSITION.
        } 
        set LatError to vdot(AngleAxis(-90, ApproachUPVector) * ApproachVector, ErrorVector).
        set LngError to vdot(ApproachVector, ErrorVector).


        if altitude < 35000 * Scale and BoostBackComplete { //or KUniverse:activevessel = vessel(ship:name) {
            set GS to groundspeed.

            if InitialError = -9999 and addons:tr:hasimpact {
                set InitialError to LngError.
            }
            set LngCtrlPID:maxoutput to max(min(abs(LngError - LngCtrlPID:setpoint) / (PIDFactor), maxAoA), 2.5) * max(0.8,min(1, abs(LngError - LngCtrlPID:setpoint)*20/max(1,RadarAlt))).
            set LngCtrlPID:minoutput to -LngCtrlPID:maxoutput.
            set LatCtrlPID:maxoutput to max(min(abs(LatError - LatCtrlPID:setpoint) / (10 * Scale), maxRoll), 0.5).
            set LatCtrlPID:minoutput to -LatCtrlPID:maxoutput.

            set LngCtrl to -LngCtrlPID:UPDATE(time:seconds, LngError).
            set LatCtrl to -LatCtrlPID:UPDATE(time:seconds, LatError).
            if LngCtrl > 0 {
                set LatCtrl to -LatCtrl.
            }

            if LandingBurnStarted and BoosterSingleEngines and Bl3LndProf {
                set maxDecel to max((ActiveRC * BoosterRaptorThrust / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to max((min(ActiveRC,5) * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 8 * Scale)) - 9.805, 0.00001).
                set maxDecel3 to max((min(ActiveRC,3) * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 12.5 * Scale)) - 9.805, 0.00001).
            }
            else if LandingBurnStarted and BoosterSingleEngines {
                set maxDecel to max((ActiveRC * BoosterRaptorThrust / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to max((min(ActiveRC,3) * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 12.5 * Scale)) - 9.805, 0.00001).
            }
            else if BoosterSingleEngines and Bl3LndProf {
                set maxDecel to max(((13-missingCount) * BoosterRaptorThrust / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to (5 * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 8 * Scale)) - 9.805.
                set maxDecel3 to (3 * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 12.5 * Scale)) - 9.805.
            }
            else if BoosterSingleEngines {
                set maxDecel to max(((13-missingCount) * BoosterRaptorThrust / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to (3 * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 12.5 * Scale)) - 9.805.
            }
            else if Bl3LndProf {
                set maxDecel to max((13 * BoosterRaptorThrust / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to (5 * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 8 * Scale)) - 9.805.
                set maxDecel3 to (3 * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 12.5 * Scale)) - 9.805.
            }
            else {
                set maxDecel to max((13 * BoosterRaptorThrust / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to (3 * BoosterRaptorThrust3 / min(ship:mass, BoosterReturnMass - 12.5 * Scale)) - 9.805.
            }
            
            set DragDecel to ((airspeed^2)/9000) * min(1,305/airspeed).

            if alt:radar < 10000 and not downToThree {
                set CorrFactor to OldCorrFactor - min(0.2,max(-45,vAng(TheTowerHeadingVector,ApproachVector) - 90)/360).
                set LngCtrlPID:setpoint to CorrFactor * groundspeed + (airspeed-280)/16.
            }
            else if LandingBurnStarted set LngCtrlPID:setpoint to 0.
            if dbactive and not LandingBurnStarted {
                set LatCtrlPID:setpoint to 0.8*(vAng(TheTowerHeadingVector,vCrs(up:vector,ApproachVector)) - 90)/(Scale^0.6).
            }
            else if LandingBurnStarted set LatCtrlPID:setpoint to 0.
        } 

        clearscreen.
        print "Lng Error: " + round(LngError) + " / " + round(LngCtrlPID:setpoint).
        print "Lat Error: " + round(LatError) + " / " + round(LatCtrlPID:setpoint).
        print "Radar Alt: " + round(RadarAlt) + "m".
        

        if altitude < 30000 and not (RSS) or altitude < 50000 and RSS {
            print "LngCtrl: " + round(LngCtrl, 2) + " / " + round(LngCtrlPID:maxoutput, 1).
            print "LatCtrl: " + round(LatCtrl, 2) + " / " + round(LatCtrlPID:maxoutput, 1).
            if defined TowerHeading print "Tower Heading: " + TowerHeading.
            print " ".
            print "IgnThr: " + round(cgThrReqIgn,2) + "  hG: " + round(cgHG) + " m".
            if defined CatchThrot print "Phase: " + cgPhase + "  Thr: " + round(CatchThrot,2) + "  tgo: " + round(cgTgo,1).
            if defined miss print "Error: " + round(miss).
            if defined cgTerminal print "MidShutdown: " + round(MidShutdownSpeed,1) + " m/s   |  Terminal Guid: " + cgTerminal.
            if EC and defined missingCount print "Eng: - missing: "+missingCount+" - inactive: "+inactiveCount.
            print " ".
            print "Max Decel: " + round(maxDecel, 2).
            print " ".
            print "MZ Rotation: " + Round(BoosterRot,1).
            print "Booster Mass: " + round(ship:mass,3).
            print "Descent Angle: " + round(vang(-velocity:surface, up:vector), 1).
            print "AoA: " + round(vAng(-velocity:surface,facing:forevector),1).
            print "GS: " + round(groundspeed,2).
            print " ".
            print "Dist.: " + round(landDistance,1) + " m     | " + RadarRatio.
            if defined tgtError print "TgtError: " + round(tgtError,1) + " m".
            print " ".
            if defined varFinal and defined varCheckAngle print round(varFinal,1) + " | " + round(varCheckAngle,1).
        }
    }
    else {
        clearscreen.
        print "Booster: Return in Progress..".
        print " ".
        print "Radar Altitude: " + round(RadarAlt).
        //if ShipExists {
        //    print "Ship Distance: " + (round(vessel(starship):distance) / 1000) + "km".
        //}
    }
    if not (LFBooster = 0) {
        print "LF on Board: " + round(LFBooster, 1) + " / " + round(LFBoosterFuelCutOff).
    }
    print " ".
    print "Steering Error: " + round(SteeringManager:angleerror, 2).
    if not BoostBackComplete print " ".
    if not BoostBackComplete print "FlipTime: " + round(FlipTime, 2).
    if LandingBurnStarted print ship:control:pilotmainthrottle.
    //print " ".
    //local unusedLines to opcodesleft.
    //print "CPU operations: " + (config:ipu-unusedLines):tostring +"/"+config:ipu + " (unused: "+opcodesleft+")".
    //print "CPU speed: " + config:ipu.

    //LogBoosterFlightData().
}


function CatchGuidance {
    parameter TgtOffset.

    local now is time:seconds.
    local dt is now - cgLastT.
    if dt < 0.001 return.
    set cgLastT to now.

    local upV  is up:vector.
    local gMag is body:mu / body:position:sqrmagnitude.
    local aMax is max(ship:availablethrust / max(ship:mass, 0.001), 0.001).

    if cgPhase = "A" {
        set cgAMax0 to max(cgAMax0, aMax).
        if MiddleEnginesShutdown and aMax < cgPhaseDrop*cgAMax0 set cgPhase to "B".
    }

    // --- disturbance ---
    local velS  is cgToSurf(velocity:surface).
    local aMeas is (velS - cgLastVel) / dt.
    local alpha is dt / (cgDistTau + dt).
    set cgDist    to cgDist + (aMeas - cgLastThrAcc - v(-gMag,0,0) - cgDist) * alpha.
    set cgLastVel to velS.
    local dRaw is cgFromSurf(cgDist).
    local dVec is upV*vdot(dRaw, upV)*cgDistGain + vxcl(upV, dRaw)*cgDistGainH.

    // --- state ---
    local pins is BoosterCore:position + BoosterHeight*0.4*upV.
    local tgt  is landingzone:position + TgtOffset.
    //else local tgt  is landingzone:position + TgtOffset - TheTowerHeadingVector:normalized * 2*BoosterHeight.
    local rel  is vxcl(upV, pins - tgt) + upV*cgHeightAboveArms().
    local vel  is velocity:surface.
    local logDue is cgLogOk() and now >= cgLogLast + cgLogPeriod.
    local logAxisAlong is v(0,0,0).
    local logAxisSide  is v(0,0,0).
    if logDue {
        set cgLogLast to now.
        set cgLogValues to lexicon().
        local logAxes is cgLogAxes().
        set logAxisAlong to logAxes[0].
        set logAxisSide  to logAxes[1].
        local relLandingzone is vxcl(upV, pins - landingzone:position).
        set cgLogValues["phase"] to cgPhase.
        set cgLogValues["alt"]   to round(altitude, 1).
        set cgLogValues["radar"] to round(RadarAlt, 2).
        set cgLogValues["hArms"] to round(vdot(rel, upV), 2).
        set cgLogValues["vzAct"] to round(vdot(vel, upV), 2).
        set cgLogValues["x"]     to round(vdot(rel, logAxisAlong), 2).
        set cgLogValues["y"]     to round(vdot(rel, logAxisSide), 2).
        set cgLogValues["vx"]    to round(vdot(vel, logAxisAlong), 2).
        set cgLogValues["vy"]    to round(vdot(vel, logAxisSide), 2).
        set cgLogValues["xLz"]   to round(vdot(relLandingzone, logAxisAlong), 2).
        set cgLogValues["yLz"]   to round(vdot(relLandingzone, logAxisSide), 2).
        set cgLogValues["aMax"]  to round(aMax, 2).
    }
    local aLast is cgFromSurf(cgLastAtot).
    local relVertical is vdot(rel + vel*cgLeadV + aLast*(0.5*cgLeadV^2), upV).
    local velVertical is vdot(vel + aLast*cgLeadV, upV).
    set rel to rel + vel*cgLead + aLast*(0.5*cgLead^2).
    set vel to vel + aLast*cgLead.
    set rel to vxcl(upV, rel) + upV*relVertical.
    set vel to vxcl(upV, vel) + upV*velVertical.

    local dz  is vdot(rel, upV) - cgHT.
    local vz  is vdot(vel, upV).
    local vTz is CatchVS.
    local rH  is vxcl(upV, rel).
    local vH  is vxcl(upV, vel).
    if logDue {
        set cgLogValues["dz"]     to round(dz, 2).
        set cgLogValues["vzPred"] to round(vz, 2).
        set cgLogValues["xPred"]  to round(vdot(rH, logAxisAlong), 2).
        set cgLogValues["yPred"]  to round(vdot(rH, logAxisSide), 2).
        set cgLogValues["vxPred"] to round(vdot(vH, logAxisAlong), 2).
        set cgLogValues["vyPred"] to round(vdot(vH, logAxisSide), 2).
        set cgLogValues["distX"]     to round(vdot(dVec, logAxisAlong), 3).
        set cgLogValues["distY"]     to round(vdot(dVec, logAxisSide), 3).
        set cgLogValues["distZ"]     to round(vdot(dVec, upV), 3).
    }

    local aThr is v(0,0,0).

    if cgPhase = "A" {
        // ---------- PHASE A: gate magnitude + retro with weak Klumpp ----------
        local hG    is cgGateHeight(cgVGate, gMag, aMax).
        set cgHG to hG.
        local dzA   is dz + cgHT - hG.
        local spd   is vel:mag.
        local retro is -vel:normalized.
        local cosT  is max(0.2, vdot(retro, upV)).
        local dPath is vdot(dVec, retro).

        local aPath is 0.
        local useFloor is false.
        if vz >= 0              set aPath to -1e6.
        else if spd <= cgVGate  set aPath to cgGateDecel.
        else if dzA > 1 { set aPath to (spd^2 - cgVGate^2)/(2*dzA/cosT). set useFloor to true. }
        else                    set aPath to 1e6.

        local aMag is aPath + gMag*cosT - dPath.
        if useFloor set aMag to max(cgThrFloorA*aMax, aMag).
        set aMag to min(aMax, max(cgThrMin*aMax, aMag)).

        set cgTgo to 2*max(0, dzA/cosT)/max(1, spd + cgVGate) + 2*max(0, hG - cgEndHeight)/max(1, cgVGate - vTz).
        local tau is max(cgTgo, cgTgoMin).

        local base is (retro + upV*cgRetroUp):normalized.
        if vz >= 0 set base to upV.
        local aNom  is base*aMag.
        local aHK   is -12*(rH - cgH*cgDE)/tau^2 - 5*vH/tau - vxcl(upV, dVec).
        local aCorr is (aHK - vxcl(upV, aNom)) * cgCorrGainA.
        local dir   is cgLimitAngle(aNom + aCorr, base, cgRetroDev):normalized.
        set aThr to dir*aMag.
        if logDue {
            set cgLogValues["S"]         to round(-(vz + vTz), 2).
            set cgLogValues["tgo"]       to round(cgTgo, 2).
            set cgLogValues["A_hG"]      to round(hG, 1).
            set cgLogValues["A_dzA"]     to round(dzA, 1).
            set cgLogValues["A_aPath"]   to round(max(-99, min(99, aPath)), 2).
            set cgLogValues["A_aMag"]    to round(aMag, 2).
            set cgLogValues["A_floor"]   to choose 1 if useFloor else 0.
            set cgLogValues["A_tau"]     to round(tau, 2).
            set cgLogValues["A_aHKX"]    to round(vdot(aHK, logAxisAlong), 2).
            set cgLogValues["A_aHKY"]    to round(vdot(aHK, logAxisSide), 2).
            set cgLogValues["A_aCorrX"]  to round(vdot(aCorr, logAxisAlong), 2).
            set cgLogValues["A_aCorrY"]  to round(vdot(aCorr, logAxisSide), 2).
            set cgLogValues["A_devBase"] to round(vang(aNom + aCorr, base), 2).
            set cgLogValues["A_entryX"]  to round(vdot(rH - cgH*cgDE, logAxisAlong), 2).
            set cgLogValues["A_entryY"]  to round(vdot(rH - cgH*cgDE, logAxisSide), 2).
        }
    } else {
        local S       is -(vz + vTz).
        local aDes    is cgThrB*aMax - gMag.
        local aCoast  is cgThrMin*aMax - gMag.
        local tiltLim is cgTiltMin + (cgTiltMax - cgTiltMin)*min(1, max(0, dz/(2*BoosterHeight))).

        // --- vertical: coast / latched brake / velocity hold ---
        local aReq is 0.
        if vz < vTz set aReq to (vz^2 - vTz^2)/(2*max(dz, 0.1)).
        if not cgBraking and aReq >= cgBrakeK*aDes set cgBraking to true.
        local aZnet is aCoast.
        if dz <= cgDzHold {
            local aEnd is 0.
            if vz < vTz set aEnd to (vz^2 - vTz^2)/(2*max(dz, cgDzHold)).
            set aZnet to max((vTz - vz)/cgTauVz, aEnd).
            set cgTerminal to true.
        } else if cgBraking set aZnet to max(aReq, aCoast).

        set cgTgo to 2*max(dz, 0)/max(S, 0.5).
        local tauH is max(0.2, cgTgo - cgHLead).
        if not (defined cgBStart) or cgBStart = 0 set cgBStart to time:seconds.

        // --- horizontal: closing-speed profile ---
        local D   is rH:mag.
        local aHf is cgHBrakeFrac*(aZnet + gMag)*tan(cgTiltMin).
        local tauP is sqrt(cgDLin/(2*aHf)).
        local aH  is v(0,0,0).
        if D > 0.05 {
            local eT   is -rH/D.
            local vc   is vdot(vH, eT).
            local vPer is vH - eT*vc.
            local availableHorizontalAccel is max(0.1, (aZnet + gMag)*tan(tiltLim)).
            local latchSpeedPlan is sqrt(2*cgHLatchFrac*aHf*D).
            local discPlan is (aHf*tauH)^2 - 2*aHf*D.
            local cruiseSpeedPlan is choose aHf*tauH - sqrt(discPlan) if discPlan > 0 else latchSpeedPlan.
            set cruiseSpeedPlan to min(cruiseSpeedPlan, latchSpeedPlan).
            local velocityErrorPlan is eT*(cruiseSpeedPlan - vc) - vPer.
            local urgency is min(1, (velocityErrorPlan:mag/cgTauVhCalm)/availableHorizontalAccel).
            local tauVh is cgTauVhCalm - (cgTauVhCalm - cgTauVhUrgent)*urgency.
            set DbgtauVh to tauVh.
            local vcP  is max(vc, 0).
            local aNeed is vcP^2/(2*max(D, 0.1)).
            if not cgHBrakeL and vc > 0 and aNeed >= cgHLatchFrac*aHf set cgHBrakeL to true.
            set cgLogValues["B_tauVh"] to round(tauVh, 2).

            local aAlong is 0.
            local logBranch is "".
            if D < cgDLin or vc <= 0 {
                set aAlong to -vcP/tauP + (D/tauP - vc)/tauVh.
                set logBranch to choose "FIN" if vc > 0 else "BACK".
            } else if cgHBrakeL {
                local latchSpeedBrake is sqrt(2*cgHLatchFrac*aHf*D).
                local discBrake is (aHf*tauH)^2 - 2*aHf*D.
                local cruiseSpeedBrake is choose aHf*tauH - sqrt(discBrake) if discBrake > 0 else latchSpeedBrake.
                set cruiseSpeedBrake to min(cruiseSpeedBrake, latchSpeedBrake).
                local cruiseCommandBrake is min((cruiseSpeedBrake - vc)/tauVh, (1 - cgHLatchFrac)*aHf).
                set aAlong to max(-aNeed, cruiseCommandBrake).
                set logBranch to "BRK".
            } else {
                local latchSpeed is sqrt(2*cgHLatchFrac*aHf*D).
                local disc is (aHf*tauH)^2 - 2*aHf*D.
                local vCr  is choose aHf*tauH - sqrt(disc) if disc > 0 else latchSpeed.
                set vCr to min(vCr, latchSpeed).
                set aAlong to min((vCr - vc)/tauVh, (1 - cgHLatchFrac)*aHf).
                set logBranch to "CRU".
                if logDue {
                    set cgLogValues["B_vCr"]    to round(vCr, 2).
                    set cgLogValues["B_vLatch"] to round(latchSpeed, 2).
                }
            }
            set aH to eT*aAlong - vPer/tauVh.
            if logDue {
                set cgLogValues["B_D"]      to round(D, 2).
                set cgLogValues["B_vc"]     to round(vc, 2).
                set cgLogValues["B_vPer"]   to round(vdot(vPer, logAxisSide), 2).
                set cgLogValues["B_aNeed"]  to round(aNeed, 3).
                set cgLogValues["B_branch"] to logBranch.
                set cgLogValues["B_aAlong"] to round(aAlong, 3).
            }
        } else {
            local tauVh is cgTauVhCalm.
            set DbgtauVh to cgTauVhCalm.
            set aH to -vH/tauVh.
            set cgLogValues["B_tauVh"] to round(tauVh, 2).
            if logDue set cgLogValues["B_branch"] to "AT".
        }
        local dragCompensation is vH*(DragDecel/max(vel:mag, 1)).
        set aH to aH + dragCompensation.
        set cgTauvH to DbgtauVh.

        set aThr to upV*aZnet + aH + upV*gMag - dVec.

        local aZ  is min(max(vdot(aThr, upV), cgThrMin*aMax), aMax).
        local aH2 is vxcl(upV, aThr).
        local hMax is min(aZ*tan(tiltLim), sqrt(max(0, aMax^2 - aZ^2))).
        if logDue {
            set cgLogValues["S"]        to round(S, 2).
            set cgLogValues["tgo"]      to round(cgTgo, 2).
            set cgLogValues["dragComp"] to round(vdot(dragCompensation, logAxisAlong), 3).
            set cgLogValues["B_aReq"]   to round(aReq, 3).
            set cgLogValues["B_aDes"]   to round(aDes, 2).
            set cgLogValues["B_aZnet"]  to round(aZnet, 3).
            set cgLogValues["B_brake"]  to choose 1 if cgBraking else 0.
            set cgLogValues["B_term"]   to choose 1 if cgTerminal else 0.
            set cgLogValues["B_tauH"]   to round(tauH, 2).
            set cgLogValues["B_tauVh"]  to round(DbgtauVh, 2).
            set cgLogValues["B_aHf"]    to round(aHf, 3).
            set cgLogValues["B_hLatch"] to choose 1 if cgHBrakeL else 0.
            set cgLogValues["B_aHDemX"] to round(vdot(aH2, logAxisAlong), 3).
            set cgLogValues["B_aHDemY"] to round(vdot(aH2, logAxisSide), 3).
            set cgLogValues["B_hMax"]   to round(hMax, 3).
            set cgLogValues["B_tiltLim"] to round(tiltLim, 1).
            set cgLogValues["B_clamp"]  to choose 1 if aH2:mag > hMax else 0.
        }
        if aH2:mag > hMax set aH2 to aH2:normalized*hMax.
        set aThr to upV*aZ + aH2.
    }

    // --- slew limit on thrust direction ---
    local dNew is aThr:normalized.
    local ang  is vang(cgLastDir, dNew).
    local step is cgSlew*dt.
    if logDue {
        set cgLogValues["aCmdX"]   to round(vdot(aThr, logAxisAlong), 3).
        set cgLogValues["aCmdY"]   to round(vdot(aThr, logAxisSide), 3).
        set cgLogValues["aCmdZ"]   to round(vdot(aThr, upV), 3).
        set cgLogValues["slewCut"] to round(max(0, ang - step), 2).
    }
    if ang > step and ang < 179 {
        local dLim is (cgLastDir*sin(ang - step) + dNew*sin(step))/sin(ang).
        set aThr to dLim:normalized * aThr:mag.
    }
    set cgLastDir to aThr:normalized.

    // --- outputs ---
    set CatchThrot to min(1, max(cgThrMin, aThr:mag/aMax)).
    local throttleRaw is CatchThrot.
    set CatchThrot to cgLastThrot + max(-cgThrRate*dt, min(cgThrRate*dt, CatchThrot - cgLastThrot)).
    set cgLastThrot to CatchThrot.
    set CatchSteer to lookDirUp(aThr, choose -cgH if cgPhase = "B" else RollVector).

    local aThrExp is facing:forevector * CatchThrot * aMax.
    set cgLastThrAcc to cgToSurf(aThrExp).
    set cgLastAtot   to cgToSurf(aThrExp + upV*(-gMag) + dVec).

    if logDue {
        local forwardVector is facing:forevector.
        set cgLogValues["thrRaw"]   to round(throttleRaw, 3).
        set cgLogValues["thr"]      to round(CatchThrot, 3).
        set cgLogValues["aThrX"]    to round(vdot(aThrExp, logAxisAlong), 3).
        set cgLogValues["aThrY"]    to round(vdot(aThrExp, logAxisSide), 3).
        set cgLogValues["aThrZ"]    to round(vdot(aThrExp, upV), 3).
        set cgLogValues["cmdTiltX"] to round(arctan2(vdot(aThr, logAxisAlong), max(0.001, vdot(aThr, upV))), 2).
        set cgLogValues["cmdTiltY"] to round(arctan2(vdot(aThr, logAxisSide), max(0.001, vdot(aThr, upV))), 2).
        set cgLogValues["fwdTiltX"] to round(arctan2(vdot(forwardVector, logAxisAlong), max(0.001, vdot(forwardVector, upV))), 2).
        set cgLogValues["fwdTiltY"] to round(arctan2(vdot(forwardVector, logAxisSide), max(0.001, vdot(forwardVector, upV))), 2).
        set cgLogValues["angErr"]   to round(steeringManager:angleerror, 2).
        set cgLogValues["rollErr"]  to round(steeringManager:rollerror, 2).
        cgLogRow().
    }
    cgLogWatch().

    // == Debug ==
    //set cgDrawThr to vecDraw(BoosterCore:position+facing:forevector*BoosterHeight*0.5, aThr:normalized*BoosterHeight, green, "aThr " + cgPhase, 1, true, 0.2).
    //set cgDrawRet to vecDraw(BoosterCore:position+facing:forevector*BoosterHeight*0.5, -velocity:surface:normalized*BoosterHeight, yellow, "retro", 1, true, 0.2).
}



function LandingThrottle {
    set minThrottle to 0.33.
    set landingRatio to Planet1G*ship:mass/max(1,ship:availableThrust) + (-verticalSpeed+CatchVS)/80.
    set thro to max(0.33, landingRatio).
    if verticalSpeed > -5 set thro to minThrottle * min(min(3,landingRatio/0.33),verticalSpeed/(CatchVS*1.5)).
    if verticalSpeed > CatchVS*1.5 set thro to minThrottle.
    if thro < 0.24 set thro to 0.24.
    if thro > 1 {
        return 1.
    } else {
        return thro.
    }
}


function LandingGuidance {
    set OffsetPosVec to vxcl(up:vector, landingzone:position-BoosterCore:position).
    set RadarRatio to max(RadarAlt/BoosterHeight,0.001).
    set landDistance to sqrt(RadarAlt^2 + PositionError:mag^2).
    set CatchPins to BoosterCore:position + BoosterHeight*0.4 * facing:forevector.
    set CatchPos to landingzone:position + MZHeight*up:vector + TheTowerHeadingVector:normalized * angleAxis(ApproachAngle/2, up:vector) - 1.2*(Scale^0.6)*TheTowerHeadingVector:normalized.
    set PredictGSVec to GSVec:normalized * min(36.5*Scale,GSVec:mag) 
        + vxcl(up:vector, facing:forevector):normalized*vAng(facing:forevector, up:vector)*min(13,ActiveRC)/(Scale*(min(7,ActiveRC)-1.3)). 
    return.
}


function AfterLandingTowerOperations {
    // <---- Command Template ---->
    // sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,1," + (12.5 * Scale) + ",true").
    // sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,0.5,24,false").
    // sendMessage(Vessel(TargetOLM), "MechazillaHeight,"+ 3*Scale + ",0.5").
    // sendMessage(Vessel(TargetOLM), "MechazillaStabilizers,0").
    // <-------------------------->
    set Idle to false.

    bGUI:hide().
    set stable to false.
    set PreDockPos to false.
    set procceed to false.
    set BoosterDockingActive to false.
    set stableTime to time:seconds*10.
    set lastMessage to time:seconds-12.
    set ALTOTime to time:seconds.
    when time:seconds - ALTOTime > 20 and airspeed < 0.1 then {StabReset().}
    set PreDockPosTime to time:seconds+280.
    set CenterTime to time:seconds+120.
    set steeringManager:maxstoppingtime to 0.1.
    //if BoosterType:contains("Block3") lock steering to lookDirUp(up:vector, -RollVector). else 
    lock steering to lookDirUp(up:vector, RollVector).
    Stabalize().
    setTowerHeadingVector().
    setTargetOLM().
    wait until stable.
    print TowerExists.
    wait 0.2.

    sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + (2 * maxpusherengage) + ",false").
    when velocity:surface:mag > 0.24 then Stabalize().

    lock PosDiff to (vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):dockingports[0]:nodeposition)):mag.
    lock RollAngle to vang(vxcl(up:vector, facing:topvector), vxcl(up:vector, Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Mount")[0]:position)).

    when stableTime + 25 < time:seconds then sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,0.4,24,false").
    when PosDiff < 2.4 * Scale then {
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.5*maxstabengage).
    }

    when PosDiff < 1.4 * Scale then {
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        set timer to time:seconds.
        when time:seconds - timer > 2 and PosDiff > 0.5 and time:seconds - stableTime > 20 then {
            if vAng(up:vector, facing:forevector) > 0.5 {
                sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.3*maxstabengage).
                wait 3.
                sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
            }
        }
    }

    when PosDiff < 0.5 then {
        HUDTEXT("Lowering Booster..", 7, 2, 20, green, false).
        sendMessage(Vessel(TargetOLM), "MechazillaHeight,"+ round(BoosterDockingHeight/2,2) + ",0.4").
        set CenterTime to time:seconds.
    }

    if PosDiff < 0.4 * Scale and velocity:surface:mag < 0.15 and (RadarAlt > 30 and not RSS or RadarAlt > 45 and RSS) and time:seconds < stableTime + 24 {
        if RollAngle > 4 or PosDiff > 0.14 * Scale {
            StabReset().
            wait until not stabResetRunning.
        }
        set PreDockPos to true.
        HUDTEXT("Docking Operations starting..", 7, 2, 20, green, false).
        BoosterDocking().
        return.
    } else set procceed to true.

    wait 0.

    until PreDockPosTime + 10 < time:seconds and procceed {
        clearScreen.
        print PosDiff.
        if vAng(up:vector, facing:forevector) > 0.6 and airspeed < 0.1 StabReset().
        if RadarAlt < 30 and PosDiff < 0.14*Scale and RollAngle < 4 {HUDTEXT("Docking Operations starting..", 7, 2, 20, green, false). BoosterDocking(). return.}
        if CenterTime + 30 < time:seconds and PosDiff < 0.4 * Scale and velocity:surface:mag < 0.15 and (RadarAlt > 30 and not RSS or RadarAlt > 45 and RSS) {
            set PreDockPosTime to time:seconds.
            set PreDockPos to true.
            SetBoosterActive().
            wait until kuniverse:canquicksave.
            kuniverse:quicksaveto("BoosterDocking").
            HUDTEXT("loading Quicksave to avoid kraken during Docking..", 7, 2, 20, yellow, false).
            wait 2.
            kuniverse:quickloadfrom("BoosterDocking").
            wait 0.2.
        }
        wait 0.1.
    }

    if RollAngle > 4 or PosDiff > 0.14 * Scale {
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.2*maxstabengage).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
        HUDTEXT("RollAngle exceeded! re-aligning..", 7, 2, 20, yellow, false).
        wait 5.
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        wait 3.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        wait 1.
    }

    HUDTEXT("Docking Operations starting..", 7, 2, 20, green, false).

    BoosterDocking().

    function StabReset {
        set stabResetRunning to true.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.2*maxstabengage).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
        if RadarAlt < 32 {
            if RadarAlt > 20 sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight - 10*Scale, 2) + ",0.4")).
            else sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight - 4*Scale, 2) + ",0.4")).
        }
        HUDTEXT("RollAngle exceeded! re-aligning..", 7, 2, 20, yellow, false).
        wait 5.
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        wait 3.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        wait 1.
        set stabResetRunning to false.
    }

    function Stabalize {
        set stable to false.
        until stable {
            if velocity:surface:mag > 0.2 {}
            else {
                wait 2.
                if velocity:surface:mag > 0.2 {}
                else {
                    set stableTime to time:seconds.
                    set stable to true.
                    HUDTEXT("Booster stable, continuing Tower Operations..", 7, 2, 20, green, false).
                }
            }
            if lastMessage + 10 < time:seconds {
                HUDTEXT("Waiting for Booster to stabalize...", 8, 2, 20, yellow, false).
                set lastMessage to time:seconds.
            }
            wait 0.5.
        }
    }
    return.
}




function BoosterDocking {
    set BoosterDockingActive to true.
    wait 1.
    set ship:control:pitch to 0.1.
    wait 0.3.
    set ship:control:pitch to 0.
    wait 0.7.
    sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
    setTowerHeadingVector().
    setTargetOLM().
    set t to time:seconds.
    lock RollAngle to vang(vxcl(up:vector, facing:topvector), vxcl(up:vector, Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Mount")[0]:position)).
    lock PosDiff to vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):dockingports[0]:nodeposition):mag.
    when ship:partstitled("Starship Orbital Launch Integration Tower Base"):length = 0 then {
        clearscreen.
        print "Roll Angle: " + round(RollAngle,1) + "°".
        print "Position Error: " + round(PosDiff, 2) + "m".
        print "AngleUp: " + round(vAng(up:vector,facing:forevector))+"°".
        wait 0.001.
        if ship:partstitled("Starship Orbital Launch Integration Tower Base"):length = 0 {
            return true.
        } else {
            if not BoosterSingleEngines MidGimbMod:doaction("free gimbal", true).
            if not BoosterSingleEngines and Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
            if not BoosterSingleEngines CtrGimbMod:doaction("free gimbal", true).
            sendMessage(Vessel(TargetOLM), ("ReDock")).
        }
    }
    if abs(RollAngle) < 5 and airspeed < 2 and PosDiff < 0.4 * Scale {
        clearscreen.
        print "Booster recovery in progress..".
        HUDTEXT("Wait for Booster docking to start..", 5, 2, 20, green, false).
        when abs(RollAngle) > 5 and ship:partstitled("Starship Orbital Launch Integration Tower Base"):length = 0 or PosDiff > 1.5 * Scale and ship:partstitled("Starship Orbital Launch Integration Tower Base"):length = 0 then {
            sendMessage(Vessel(TargetOLM), "EmergencyStop").
            print "Emergency Shutdown commanded! Roll Angle exceeded: " + round(RollAngle, 1).
            //print "Continue manually with great care..".
            HUDTEXT("Emergency Reset commanded! Roll Angle exceeded: " + round(RollAngle, 1), 10, 2, 20, red, false).
            //HUDTEXT("Continue manually with great care..", 10, 2, 20, red, false).
            sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
            wait 5.
            sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
            wait 3.
            sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
            wait 1.
            reboot.
        }

        when PosDiff > 0.4 * Scale then {
            HUDTEXT("Wait for Booster to stabilize..", 5, 2, 20, yellow, false).
            set t to time:seconds.
            until time:seconds > t + 5 {wait 0.}
            set t to time:seconds.
            return true.
        }
        until time:seconds > t + 5 {wait 0.}

        sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight, 2) + ",0.4")).
        DeactivateGridFins().
        set LandingTime to time:seconds.
        when LandingTime + 1 < time:seconds then {
            set ship:control:pitch to 0.1.
            wait 0.3.
            set ship:control:pitch to 0.
        }
        clearscreen.
        HUDTEXT("Booster docking in progress..", 50, 2, 20, green, false).

        when time:seconds > LandingTime + 50 * Scale and not (BoosterDocked) then {
            HUDTEXT("Docking Booster..", 10, 2, 20, green, false).
            sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight - 0.3*Scale, 2) + ",0.05")).
            wait 6 * Scale.
            sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight, 2) + ",0.05")).
            wait 6 * Scale.
            return false.
        }
        when ship:partstitled("Starship Orbital Launch Integration Tower Base"):length > 0 then {
            set BoosterDocked to true.
        }

        when BoosterDocked then {
            HUDTEXT("Booster Docked! Resetting tower..", 20, 2, 20, green, false).
            sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight + 3*Scale, 2) + ",0.5")).
            sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,2.5,35,true").
            set DockedTime to time:seconds.
            if ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
                if ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("ModuleAnimateGeneric"):hasevent("open clamps + qd") {
                    ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("ModuleAnimateGeneric"):DoAction("toggle clamps + qd", true).
                }
            }
            when time:seconds > DockedTime + 7.5 then {
                sendMessage(Vessel(TargetOLM), "MechazillaHeight,0,0.6").
                sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,5,35,true").
                sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,1," + (12.5 * Scale) + ",true")).
                sendMessage(Vessel(TargetOLM), "MechazillaHeight,1,1.2").
                if not oldArms {sendMessage(Vessel(TargetOLM), "MechazillaStabilizers,0").}
                when time:seconds > DockedTime + 20 then {
                    sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,5,90,true").
                    when time:seconds > DockedTime + 30 then {
                        set TowerReset to true.
                        HUDTEXT("Booster recovery complete, tower has been reset!", 10, 2, 20, green, false).
                        //if BoosterCore:getmodule("ModuleSepPartSwitchAction"):getfield("current decouple system") = "Decoupler" {
                        //BoosterCore:getmodule("ModuleSepPartSwitchAction"):DoAction("next decouple system", true).
                        //}
                        reboot.
                    }
                }
            }
        }
    }
    else {
        clearscreen.
        sendMessage(Vessel(TargetOLM), "EmergencyStop").
        print "Emergency Shutdown commanded! Roll Angle exceeded: " + round(RollAngle, 1).
        //print "Continue manually with great care..".
        HUDTEXT("Emergency Reset commanded! Roll Angle exceeded: " + round(RollAngle, 1), 10, 2, 20, red, false).
        //HUDTEXT("Continue manually with great care..", 10, 2, 20, red, false).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
        wait 5.
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        wait 3.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        wait 1.
        reboot.
    }
}





function LogBoosterFlightData {
    if LogData {
        if homeconnection:isconnected {
            if defined PrevLogTime {
                set TimeStep to 1.
                if timestamp(time:seconds) > PrevLogTime + TimeStep {
                    set DistanceToTarget to (vxcl(up:vector, landingzone:position - ship:position):mag * (ship:body:radius / 1000 * 2 * constant:pi) / 360).
                    LOG (timestamp():clock + "," + DistanceToTarget + "," + altitude + "," + ship:verticalspeed + "," + airspeed + "," + LngError + "," + LatError + "," + vang(ship:facing:forevector, -velocity:surface) + "," + throttle + "," + (ship:mass * 1000)) to "0:/BoosterFlightData.csv".
                    set PrevLogTime to timestamp(time:seconds).
                }
            }
            else {
                set PrevLogTime to timestamp(time:seconds).
                LOG "Time, Distance to Target (km), Altitude (m), Vertical Speed (m/s), Airspeed (m/s), Longitude Error (m), Latitude Error (m), Actual AoA (°), Throttle (%), Mass (kg)" to "0:/BoosterFlightData.csv".
            }
        }
    }
}


function sendMessage{
    parameter ves, msg.
    set cnx to ves:connection.
    if cnx:isconnected {
        if cnx:sendmessage(msg) {
            print "message sent..(" + msg + ")".
        }
        else {
            print "message could not be sent..".
        }.
    }
    else {
        print "connection could not be established..".
    }
}


function SetBoosterActive {
    if KUniverse:activevessel = vessel("Booster") {}
    else if time:seconds > lastVesselChange + 2 {
        if not (vessel("Booster"):isdead) {
            if RSS {
                SetLoadDistances(1650000).
            }
            else if KSRSS {
                SetLoadDistances(1000000).
            }
            else {
                SetLoadDistances(350000).
            }
            HUDTEXT("Setting focus to Booster..", 3, 2, 20, yellow, false).
            KUniverse:forceactive(vessel("Booster")).
            set lastVesselChange to time:seconds.
        }
    }
}


function SetStarshipActive {
    if KUniverse:activevessel = vessel(ship:name) and time:seconds > lastVesselChange + 2 and StarshipExists {
        if RSS {
            SetLoadDistances(1650000).
        }
        else if KSRSS {
            SetLoadDistances(1000000).
        }
        else {
            SetLoadDistances(350000).
        }
        HUDTEXT("Setting focus to Ship..", 3, 2, 20, yellow, false).
        KUniverse:forceactive(vessel(starship)).
        set lastVesselChange to time:seconds.
    }
    else {}
}

function SetLoadDistances {
    parameter distance.

    if distance = "default" {
        set ship:loaddistance:flying:unload to 22500.
        set ship:loaddistance:flying:load to 2250.
        wait 0.001.
        set ship:loaddistance:flying:pack to 25000.
        set ship:loaddistance:flying:unpack to 2000.
        wait 0.001.
        set ship:loaddistance:suborbital:unload to 15000.
        set ship:loaddistance:suborbital:load to 2250.
        wait 0.001.
        set ship:loaddistance:suborbital:pack to 10000.
        set ship:loaddistance:suborbital:unpack to 200.
        wait 0.001.
        set ship:loaddistance:landed:unload to 2500.
        set ship:loaddistance:landed:load to 2250.
        wait 0.001.
        set ship:loaddistance:landed:pack to 350.
        set ship:loaddistance:landed:unpack to 200.
        wait 0.001.
    }
    else if distance = "low" {
        set ship:loaddistance:flying:unload to 22500.
        set ship:loaddistance:flying:load to 4250.
        wait 0.001.
        set ship:loaddistance:flying:pack to 25000.
        set ship:loaddistance:flying:unpack to 4000.
        wait 0.001.
        set ship:loaddistance:suborbital:unload to 15000.
        set ship:loaddistance:suborbital:load to 4250.
        wait 0.001.
        set ship:loaddistance:suborbital:pack to 10000.
        set ship:loaddistance:suborbital:unpack to 400.
        wait 0.001.
        set ship:loaddistance:landed:unload to 8500.
        set ship:loaddistance:landed:load to 4250.
        wait 0.001.
        set ship:loaddistance:landed:pack to 3500.
        set ship:loaddistance:landed:unpack to 2000.
        wait 0.001.
    }
    else {
        set ship:loaddistance:flying:unload to distance.
        set ship:loaddistance:flying:load to distance - 5000.
        wait 0.001.
        set ship:loaddistance:flying:pack to distance - 2500.
        set ship:loaddistance:flying:unpack to distance - 10000.
        wait 0.001.
        set ship:loaddistance:suborbital:unload to distance.
        set ship:loaddistance:suborbital:load to distance - 5000.
        wait 0.001.
        set ship:loaddistance:suborbital:pack to distance - 2500.
        set ship:loaddistance:suborbital:unpack to distance - 10000.
        wait 0.001.
        set ship:loaddistance:landed:unload to distance.
        set ship:loaddistance:landed:load to distance - 5000.
        wait 0.001.
        set ship:loaddistance:landed:pack to distance - 2500.
        set ship:loaddistance:landed:unpack to distance - 10000.
        wait 0.001.
    }
}


function CheckFuel {
    for res in bCH4Tank:resources {
        if res:name = "LiquidFuel" {
            set LFBooster to res:amount.
            set LFBoosterCap to res:capacity.
            if LFBooster < LFBoosterFuelCutOff and not BoosterLanded and SinglePartBooster {
                BoosterCore:shutdown.
            } else if LFBooster < (LFBoosterFuelCutOff*1.1) and not BoosterLanded and (ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0) DumpVents[1]:doaction("shutdown engine", true).
        }
        if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
            set LFBooster to res:amount.
            set LFBoosterCap to res:capacity.
            if LFBooster < LFBoosterFuelCutOff and not BoosterLanded and SinglePartBooster {
                BoosterCore:shutdown.
            } else if LFBooster < (LFBoosterFuelCutOff*1.1) and not BoosterLanded and (ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0) DumpVents[1]:doaction("shutdown engine", true).
        }
        if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
            set OxBooster to res:amount.
            set OxBoosterCap to res:capacity.
        }
    }
    if not SinglePartBooster {
        for res in bCMNDome:resources {
            if res:name = "LiquidFuel" {
                set LFBooster to LFBooster + res:amount.
                set LFBoosterCap to LFBoosterCap + res:capacity.
            }
            if res:name = "LqdMethane" {
                set LFBooster to LFBooster+res:amount.
                set LFBoosterCap to LFBoosterCap+res:capacity.
            }
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set OxBooster to res:amount.
                set OxBoosterCap to res:capacity.
                if ((LFBoosterFuelCutOff*1.1)/LFBoosterCap) > OxBooster/OxBoosterCap DumpVents[0]:doaction("shutdown engine", true).
            }
        }
        for res in BoosterCore:resources {
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set OxBooster to res:amount.
                set OxBoosterCap to res:capacity.
                if ((LFBoosterFuelCutOff*1.1)/LFBoosterCap) > OxBooster/OxBoosterCap DumpVents[0]:doaction("shutdown engine", true).
            }
        }
        if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 for res in FWD:resources {
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to true.
            }
            if res:name = "LiquidFuel" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to false.
            }
        }
    }
}


function setLandingZone {
    if homeconnection:isconnected {
        if exists("0:/settings.json") {
            set L to readjson("0:/settings.json").
            if L:haskey("Log Data") {
                if L["Log Data"] = "true" {
                    set LogData to true.
                }
            }
            if L:haskey("Launch Coordinates") {
                if RSS {
                    set landingzone to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117), L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)).
                    set offshoreSite to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117)+0.05, L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)+0.3).
                }
                else if KSRSS {
                    set landingzone to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117), L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)).
                    set offshoreSite to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117)+0.05, L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)+0.5).
                }
                else {
                    set landingzone to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(-000.0972), L["Launch Coordinates"]:split(",")[1]:toscalar(-074.5577)).
                    set offshoreSite to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(-000.0972)+0.02, L["Launch Coordinates"]:split(",")[1]:toscalar(-074.5577)+0.9).
                }
            }
            else {
                if RSS {
                    set landingzone to latlng(28.549072,-80.655925).
                }
                else if KSRSS {
                    if Rescale {
                        set landingzone to latlng(-0.0970,-74.5833).
                    }
                    else {
                        set landingzone to latlng(28.497545,-80.535394).
                    }
                }
                else {
                    set landingzone to latlng(-0.0972,-74.5562).
                }
            }
        }
    }
    else {
        if RSS {
            set landingzone to latlng(28.549072,-80.655925).
        }
        else if KSRSS {
            if Rescale {
                set landingzone to latlng(-0.0970,-74.5833).
            }
            else {
                set landingzone to latlng(28.497545,-80.535394).
            }
        }
        else {
            set landingzone to latlng(-0.0972,-74.5562).
        }
        wait 1.
        setLandingZone().
    }
}


function setTargetOLM {
    list targets in OLMTargets.
    if OLMTargets:length > 0 {
        for x in OLMTargets {
            if x:name:contains("OrbitalLaunchMount") {
                set TowerExists to true.
                if vxcl(up:vector, x:position - landingzone:position):mag < 200 or vxcl(up:vector, BoosterCore:position - x:position):mag < 70 {
                    set TargetOLM to x:name.
                }
            }
        }
    }
}


function ActivateGridFins {
    if GG {
    for fin in GridFins {
        if fin:hasmodule("ModuleControlSurface") {
            fin:getmodule("ModuleControlSurface"):DoAction("activate pitch controls", true).
            fin:getmodule("ModuleControlSurface"):DoAction("activate yaw control", true).
            fin:getmodule("ModuleControlSurface"):DoAction("activate roll control", true).
        }
        if fin:hasmodule("SyncModuleControlSurface") {
            fin:getmodule("SyncModuleControlSurface"):DoAction("activate pitch controls", true).
            fin:getmodule("SyncModuleControlSurface"):DoAction("activate yaw control", true).
            fin:getmodule("SyncModuleControlSurface"):DoAction("activate roll control", true).
        }
    }
    }
}


function DeactivateGridFins {
    if GG {
        for fin in GridFins {
            if fin:hasmodule("ModuleControlSurface") {
                fin:getmodule("ModuleControlSurface"):DoAction("deactivate pitch control", true).
                fin:getmodule("ModuleControlSurface"):DoAction("deactivate yaw control", true).
                fin:getmodule("ModuleControlSurface"):DoAction("deactivate roll control", true).
            }
            if fin:hasmodule("SyncModuleControlSurface") {
                fin:getmodule("SyncModuleControlSurface"):DoAction("deactivate pitch control", true).
                fin:getmodule("SyncModuleControlSurface"):DoAction("deactivate yaw control", true).
                fin:getmodule("SyncModuleControlSurface"):DoAction("deactivate roll control", true).
            }
        }
    }
}


function setTowerHeadingVector {
    if not (LandSomewhereElse) {
        if not (TargetOLM = "false") and not LandSomewhereElse {
            if GfC {
                if PadB set ArmCenterVec to Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position. 
                else set ArmCenterVec to Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position. 
                lock RollVector to vxcl(up:vector, ArmCenterVec - BoosterCore:position).
                if Vessel(TargetOLM):distance < 2100 {
                    if PadB set TowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Vessel(TargetOLM):PARTSNAMED("OLIT.2")[0]:position)*angleAxis(-3.8,up:vector).
                    else set TowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
                } else set TowerHeadingVector to angleAxis(-6,up:vector) * vCrs(up:vector, north:vector).
            } else {
                lock RollVector to vxcl(up:vector, velocity:surface).
                set TowerHeadingVector to angleAxis(-6,up:vector) * vCrs(up:vector, north:vector).
            }
        }
    }
}


function GetBoosterRotation {
    if not (TargetOLM = "false") and RadarAlt < 240 * Scale and GfC and not LandSomewhereElse and not cAbort {
        if PadB {
            if RadarAlt < 0.9*BoosterHeight {
                set varVec to vxcl(up:vector, BoosterCore:position + BoosterCore:facing:forevector*(BoosterHeight*0.3-RadarAlt) - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position).
                set varPredctVec to vxcl(up:vector, BoosterCore:position + BoosterCore:facing:forevector*(BoosterHeight*0.4-RadarAlt) - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position + min(3,cgTgo)*vxcl(TowerHeadingVector,GSVec)*0.2).
            } else {
                set varVec to vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position).
                set varPredctVec to vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position + cgTgo*vxcl(TowerHeadingVector,GSVec)*0.3).
            }
        } else {
            if RadarAlt < 0.9*BoosterHeight {
                set varVec to vxcl(up:vector, BoosterCore:position + BoosterCore:facing:forevector*(BoosterHeight*0.3-RadarAlt) - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position).
                set varPredctVec to vxcl(up:vector, BoosterCore:position + BoosterCore:facing:forevector*(BoosterHeight*0.4-RadarAlt) - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position + min(3,cgTgo)*vxcl(TowerHeadingVector,GSVec)*0.2).
            } else {
                set varVec to vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position).
                set varPredctVec to vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position + cgTgo *vxcl(TowerHeadingVector,GSVec)*0.3).
            }
        }
        set varVecFinal to (varVec + varPredctVec)/2.
        set varFinal to vang(varVecFinal, TowerHeadingVector).

        if vAng(vCrs(TowerHeadingVector,up:vector),varVecFinal) < 90 set varFinal to -varFinal.

        //set drawMZA to vecDraw(Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position,varVecFinal,yellow,"Arm Angle",1.3,true,0.05).
        //set drawTHV to vecDraw(Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position,12*TowerHeadingVector:normalized,red,"THV",1,true, 0.07).
        //set drawTHV2 to vecDraw(Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position+5*up:vector,-18*TowerHeadingVector:normalized,red,"THV",1,true, 0.07).
        //set drawGSVec to vecDraw(Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position + varVecFinal,-cgTgo*vxcl(TowerHeadingVector,GSVec),blue,"GS",1.3,true, 0.05).
        //set drawMZA to vecDraw(Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position,varVecFinal,yellow,"Arm Angle",2,true,0.05).
        //set drawTHV to vecDraw(Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position,12*TowerHeadingVector:normalized,red,"THV",1,true, 0.1).

        return min(max(varFinal, -64), 48).
    }
}


function SetGridFinAuthority {
    parameter x.
    for fin in GridFins {
        if fin:hasmodule("ModuleControlSurface") {
            fin:getmodule("ModuleControlSurface"):SetField("authority limiter", x).
        }
        if fin:hasmodule("SyncModuleControlSurface") {
            fin:getmodule("SyncModuleControlSurface"):SetField("authority limiter", x).
        }
    }
}

function PollUpdate {
    if not AllOnce {set AllSet to true. set AllOnce to true.}
    list targets in OLMTargets.
    if OLMTargets:length > 0 {
        for x in OLMTargets {
            if x:name:contains("OrbitalLaunchMount") {
                set TowerExists to true.
                set GT to true.
            }
        }
    } 
    if not TowerExists {
        set GT to false.
    }

    if BoosterEngines[0]:hasphysics {
        if BoosterSingleEngines and EC {
            set missingCount to 0.
            set inactiveCount to 0.
            //for eng in BoosterSingleEnginesRC {
            //    if eng:hassuffix("activate") {if eng:thrust < 60*Scale set inactiveCount to inactiveCount + 1.}
            //    else set missingCount to missingCount + 1.
            //}
            for eng in BoosterSingleEnginesRC {
                if not eng:hassuffix("activate") set missingCount to missingCount + 1.
                else if eng:getmodule("ModuleEnginesFX"):getfield("Status"):contains("Off") {}
                else if eng:getmodule("ModuleEnginesFX"):getfield("Status"):contains("Nominal") {}
                else if eng:getmodule("ModuleEnginesFX"):getfield("Status"):contains("Failed") set missingCount to missingCount + 1.
                else set inactiveCount to inactiveCount + 1.
                if MiddleEnginesShutdown set inactiveCount to max(0,inactiveCount-10).
            }
            if not BoostBackComplete and ErrorVector:mag > BoosterGlideDistance + 5450 * Scale {
                if (missingCount > 2 and not RSS) or missingCount > 3 set GE to false.
                else if inactiveCount > 3 set GE to false.
                else set GE to true.
            } else if LandingBurnEC and not MiddleEnginesShutdown {
                if (missingCount > 1 and inactiveCount > 1 and not RSS) 
                    or (missingCount > 2 and not RSS) or (missingCount > 2 and inactiveCount < 1) 
                    or (inactiveCount > 1 and missingCount > 2) or missingCount > 3 set GE to false.
                else if (inactiveCount > 2 and not RSS) or inactiveCount > 3 set GE to false.
                else set GE to true.
                if BoosterSingleEnginesRC[0]:hassuffix("activate") and BoosterSingleEnginesRC[1]:hassuffix("activate") and BoosterSingleEnginesRC[2]:hassuffix("activate") {
                    if BoosterSingleEnginesRC[0]:thrust < 60*Scale {
                        set CounterEngine to true.
                        set ctr0fail to true.
                    }
                    else if BoosterSingleEnginesRC[1]:thrust < 60*Scale {
                        set CounterEngine to true.
                        set ctr1fail to true.
                    }
                    else if BoosterSingleEnginesRC[2]:thrust < 60*Scale {
                        set CounterEngine to true.
                        set ctr2fail to true.
                    }
                }
                else set CounterEngine to true.
            } else if MiddleEnginesShutdown {
                if inactiveCount > 0 set GE to false.
                else set GE to true.
            }
        }
        else set GE to true.
    } else {set GE to false.}

    if GridfinsType = "Vista" {
        if ship:partsnamed("Sep.Gridfin"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("Sep.Gridfin"):length < Gridfins:length and ship:partsnamed("Sep.Gridfin"):length > 0 
            set Gridfins to ship:partsnamed("Sep.Gridfin").
    }
    else if GridfinsType = "Block1" {
        if ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length < Gridfins:length and ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length > 0 
            set Gridfins to ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN").
    }
    else if GridfinsType = "Block3" {
        if ship:partsnamed("Block.3.Fin"):length < GridfinLength and ship:partsnamed("FNB.BL3.BOOSTERFIN"):length < GridfinLength and ship:partsnamed("FNB.BL3.GRIDFIN"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("Block.3.Fin"):length < Gridfins:length and ship:partsnamed("Block.3.Fin"):length > 0 
            set Gridfins to ship:partsnamed("Block.3.Fin").
        else if ship:partsnamed("FNB.BL3.BOOSTERFIN"):length < Gridfins:length and ship:partsnamed("FNB.BL3.BOOSTERFIN"):length > 0 
            set Gridfins to ship:partsnamed("FNB.BL3.BOOSTERFIN").
        else if ship:partsnamed("FNB.BL3.GRIDFIN"):length < Gridfins:length and ship:partsnamed("FNB.BL3.GRIDFIN"):length > 0 
            set Gridfins to ship:partsnamed("FNB.BL3.GRIDFIN").
    }
    else {
        if ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN"):length < Gridfins:length and ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN"):length > 0 
            set Gridfins to ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN").
    }
    
    if not GTn set GTn to true.

    CheckFuel().

    if PollTimer < 0 and not GF and FC and not BoostBackComplete {
        set GFnoGO to true.
        set BoostBackComplete to true.
        unlock throttle.
        lock throttle to 0.
    }

    if (ErrorVector:mag < BoosterGlideDistance + 3600 * Scale) and not BoostBackComplete and not GFnoGO and FC {
        if LFBooster > LFBoosterFuelCutOff * 1.1 {
            if PollTimer > 30 and LFBooster > LFBoosterFuelCutOff * 3.05 set GF to true.
            else if PollTimer > 15 and LFBooster > LFBoosterFuelCutOff * 1.55 set GF to true.
            else if PollTimer > -5 and LFBooster > LFBoosterFuelCutOff * 1.15 set GF to true.
            else if LFBooster > LFBoosterFuelCutOff * 1.12 set GF to true.
        } 
        else set GF to false.
    } 
    else if (ErrorVector:mag > BoosterGlideDistance) and not BoostBackComplete and not GFnoGO and FC {
        if LFBooster > LFBoosterFuelCutOff * 0.95 {
            if PollTimer > -10 and LFBooster > LFBoosterFuelCutOff * 1.15 set GF to true.
            else if PollTimer > -15 and LFBooster > LFBoosterFuelCutOff * 1.05 set GF to true.
        } 
        else if PollTimer > 0 set GF to true. 
        else set GF to false.
    } 
    else if BoostBackComplete and not GFnoGO and FC {
        if LFBooster > LFBoosterFuelCutOff * (0.9 / Scale^0.5) and not LandingBurnStarted set GF to true.
        else if LandingBurnStarted {
            if MiddleEnginesShutdown set GF to true. else set GF to true.
        }
        else set GF to false.
    }
    if rebooted set GF to true.


    if GD and GE and GF and GT and GG and GTn and not cAbort and not offshoreDivert {
        set GfC to true.
    } else {
        set GfC to false.
    }
}


function GUIupdate {

    if vAng(facing:forevector, vxcl(up:vector, landingzone:position - BoosterCore:position)) < 90 set currentPitch to 360-vAng(facing:forevector,up:vector).
    else set currentPitch to vAng(facing:forevector,up:vector).
    if round(currentPitch) = 360 set currentPitch to 0.

    if ShipConnectedToBooster and (ShipType:contains("Block2") or ShipType:contains("Block3")) set bAttitude:style:bg to "starship_img/StackAttitude/Block2/"+round(currentPitch):tostring.
    else if ShipConnectedToBooster set bAttitude:style:bg to "starship_img/StackAttitude/"+round(currentPitch):tostring.
    else if BoosterType:contains("Block3") set bAttitude:style:bg to "starship_img/BoosterAttitude/Block3/"+round(currentPitch):tostring.
    else set bAttitude:style:bg to "starship_img/BoosterAttitude/"+round(currentPitch):tostring.

    if cAbort set GDlamp:style:bg to "starship_img/telemetry_red".

    if not MaxQ and airspeed > 2 {
        if qCheck = 1 {
            set LastQ to ship:q.
            set qCheck to qCheck + 1.
        } else if qCheck < 10 {
            set qCheck to qCheck + 1.
        }
        else if LastQ > ship:q set MaxQ to true.
        else set qCheck to 1.
    }

    set boosterAltitude to RadarAlt.
    set boosterSpeed to ship:airspeed.
    set boosterThrust to 0.
        set ActiveRB to 0.
        set ActiveRC to 0.

    if BoosterSingleEngines and not findingEngines {
        for eng in BoosterSingleEnginesRB {
            if eng:hassuffix("activate") {
                if eng:thrust > 60*Scale set ActiveRB to ActiveRB + 1.
                set boosterThrust to boosterThrust + eng:thrust.
            }
        }
        for eng in BoosterSingleEnginesRC {
            if eng:hassuffix("activate") {
                if eng:thrust > 60*Scale set ActiveRC to ActiveRC + 1.
                set boosterThrust to boosterThrust + eng:thrust.
            }
        }
    } 
    else set boosterThrust to BoosterEngines[0]:thrust.

    for res in bLOXTank:resources {
        if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
            set boosterLOX to res:amount.
            set boosterLOXCap to res:capacity.
        }
    }
    for res in bCH4Tank:resources {
        if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
            set boosterCH4 to res:amount.
            set boosterCH4Cap to res:capacity.
            set methane to true.
        }
        if res:name = "LiquidFuel" {
            set boosterCH4 to res:amount.
            set boosterCH4Cap to res:capacity.
            set methane to false.
        }
    }
    if not SinglePartBooster {
        for res in BoosterCore:resources {
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set boosterLOX to boosterLOX + res:amount.
                set boosterLOXCap to boosterLOXCap + res:capacity.
            }
        }
        for res in FWD:resources {
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to true.
            }
            if res:name = "LiquidFuel" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to false.
            }
        }
        for res in bCMNDome:resources {
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set boosterLOX to boosterLOX + res:amount.
                set boosterLOXCap to boosterLOXCap + res:capacity.
            }
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to true.
            }
            if res:name = "LiquidFuel" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to false.
            }
        }
    }

    set Mode to "NaN".
    if throttle > 0 {
        if not BoosterSingleEngines and boosterThrust > 60*Scale {
            set lastMode to Mode.
            if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
            }
            if Mode = lastMode set ModeChanged to false. else set ModeChanged to true.

            if not BoosterType:contains("Block3") {
                if (Mode = "CenterThree" or Mode = "Center Three" or Mode = "Core") and ModeChanged {
                    set ActiveRC to 3.
                    set x to 1.
                    until x > 3 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                } else if (Mode = "2Inner" or Mode = "MiddleTwo") and ModeChanged {
                    set ActiveRC to 5.
                    set x to 1.
                    until x > 13 {
                        if x = 1 or x = 2 or x = 3 or x = 7 or x = 11 set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        else set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                } else if (Mode = "Middle Inner" or Mode = "Inner" or Mode = "Middle Ten" or Mode = "MiddleEight") and ModeChanged {
                    set ActiveRC to 13.
                    set x to 1.
                    until x > 13 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                } else if (Mode = "All Engines" or Mode = "All" or Mode = "Outer Twenty" or Mode = "OuterTwenty") and ModeChanged {
                    set ActiveRC to 33.
                    set x to 1.
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        set x to x+1.
                    }
                }
            } else {
                if (Mode = "CenterThree" or Mode = "Center Three" or Mode = "Core") and ModeChanged {
                    set ActiveRC to 3.
                    set x to 1.
                    until x > 3 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                } else if (Mode = "2Inner" or Mode = "MiddleTwo" or Mode = "Middle Two") and ModeChanged {
                    set ActiveRC to 5.
                    set x to 1.
                    until x > 13 {
                        if x = 1 or x = 2 or x = 3 or x = 6 or x = 11 set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        else set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                } else if (Mode = "Middle Inner" or Mode = "Inner" or Mode = "Middle Ten" or Mode = "MiddleEight" or Mode = "Middle Eight") and ModeChanged {
                    set ActiveRC to 13.
                    set x to 1.
                    until x > 13 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                } else if (Mode = "All Engines" or Mode = "All" or Mode = "Outer Twenty" or Mode = "OuterTwenty") and ModeChanged {
                    set ActiveRC to 33.
                    set x to 1.
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        set x to x+1.
                    }
                } else if Mode = "NaN" {
                    print("Mode not found").
                }
            }
        } 
        else if boosterThrust > 60*Scale and not findingEngines {
            set z to 1.
            if ShipConnectedToBooster or BoosterType:contains("Block3") { 
                for uieng in BoosterSingleEnginesRB {
                    if uieng:hassuffix("activate") and not BoosterType:contains("Block3") {
                        if uieng:thrust > 60*Scale set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster/" + (z+13).
                        else set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster/0".
                    }
                    else if uieng:hassuffix("activate") {
                        if uieng:thrust > 60*Scale set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster3/" + (z+13).
                        else set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster3/0".
                    }
                    set z to z+1.
                }
                set z to 1.
            }
            for uieng in BoosterSingleEnginesRC {
                if uieng:hassuffix("activate") and not BoosterType:contains("Block3") {
                    if uieng:thrust > 60*Scale set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster/" + (z).
                    else set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster/0".
                }
                else if uieng:hassuffix("activate") {
                    if uieng:thrust > 60*Scale set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster3/" + (z).
                    else set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster3/0".
                }
                set z to z+1.
            }
        } 
        else 
            for EngLbl in EngClusterDisplay {
                set EngLbl:style:bg to "starship_img/EngPicBooster/0".
            }
    }
    else {
        for EngLbl in EngClusterDisplay {
            set EngLbl:style:bg to "starship_img/EngPicBooster/0".
        }
    }
    
    set bSpeed:text to "<b><size=24>SPEED</size>          </b> " + round(boosterSpeed*3.6) + " <size=24>KM/H</size>".
    if boosterAltitude > 99999 {
        set bAltitude:text to "<b><size=24>ALTITUDE</size>       </b> " + round(boosterAltitude/1000) + " <size=24>KM</size>".
    } else if boosterAltitude > 999 {
        set bAltitude:text to "<b><size=24>ALTITUDE</size>       </b> " + round(boosterAltitude/1000,1) + " <size=24>KM</size>".
    } else {
        set bAltitude:text to "<b><size=24>ALTITUDE</size>      </b> " + round(boosterAltitude) + " <size=24>M</size>".
    }
    set bThrust:text to "<b>Thrust: </b> " + round(boosterThrust) + " kN" + "          Throttle: " + max(0,min(round(throttle,2)*100,100)) + "%".

    set boosterLOX to boosterLOX*100/boosterLOXCap.
    set boosterCH4 to boosterCH4*100/boosterCH4Cap.

    set bLOXLabel:text to "<b>LOX</b>   ".// + round(boosterLOX,1) + " %".
    set bLOXSlider:style:overflow:right to -196*TScale + 2*round(boosterLOX,1)*TScale.
    set bLOXNumber:text to round(boosterLOX,1) + "%".

    if methane {
        set bCH4Label:text to "<b>CH4</b>   ".// + round(boosterCH4,1) + " %".
        set bCH4Slider:style:overflow:right to -196*TScale + 2*round(boosterCH4,1)*TScale.
        set bCH4Number:text to round(boosterCH4,1) + "%".
    } else {
        set bCH4Label:text to "<b>Fuel</b>   ".// + round(boosterCH4,1) + " %".
        set bCH4Slider:style:overflow:right to -196*TScale + 2*round(boosterCH4,1)*TScale.
        set bCH4Number:text to round(boosterCH4,1) + "%".
    }

    if boosterLOX < 1 and boosterLOX > 0.5 set bLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
    else if boosterLOX < 0.5 set bLOXSlider:style:bg to "".
    else set bLOXSlider:style:bg to "starship_img/telemetry_fuel".
    if boosterCH4 < 1 and boosterCH4 > 0.5 set bCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
    else if boosterCH4 < 0.5 set bCH4Slider:style:bg to "".
    else set bCH4Slider:style:bg to "starship_img/telemetry_fuel".

    set missionTimerNow to time:seconds-missionTimer.
    if missionTimerNow < 0 {
        set missionTimerNow to -missionTimerNow.
        set TMinus to true.
    } 
    else set TMinus to false.

    set hoursV to missionTimerNow/60/60.
    set Thours to round(hoursV).
    if hoursV < Thours set Thours to Thours - 1.

    set minV to missionTimerNow/60 - Thours*60.
    set Tminutes to round(minV).
    if minV < Tminutes set Tminutes to Tminutes - 1.
    
    set Tseconds to missionTimerNow - Thours*60*60 - Tminutes*60.
    set Tseconds to floor(Tseconds).

    if Thours < 9.1 set Thours to "0"+Thours.
    if Tminutes < 9.1 set Tminutes to "0"+Tminutes.
    if Tseconds < 9.1 set Tseconds to "0"+Tseconds.

    if TMinus set missionTimeLabel:text to "T- "+Thours+":"+Tminutes+":"+Tseconds.
    else set missionTimeLabel:text to "T+ "+Thours+":"+Tminutes+":"+Tseconds.
    

    if flipStartTime > 0 {
        if RSS set PollTimer to flipStartTime+45-Block3PollTime-time:seconds.    
        else if KSRSS set PollTimer to flipStartTime+55-Block3PollTime-time:seconds.    
        else set PollTimer to flipStartTime+50-Block3PollTime-time:seconds.
    } 
    if GfC set message4:text to "Current decision: <b><color=green>GO</color></b>".
    else set message4:text to "Current decision: <b><color=red>NOGo</color></b>".

    if GT set data1:text to "Tower: <b><color=green>GO</color></b>".
    else set data1:text to "Tower: <b><color=red>NOGo</color></b>".

    if GE set data2:text to "Engines: <b><color=green>GO</color></b>".
    else set data2:text to "Engines: <b><color=red>NOGo</color></b>".

    if GF set data25:text to "Fuel: <b><color=green>GO</color></b>".
    else set data25:text to "Fuel: <b><color=red>NOGo</color></b>".

    if GG set data3:text to "Gridfins: <b><color=green>GO</color></b>".
    else set data3:text to "Gridfins: <b><color=red>NOGo</color></b>".

    if GTn set data35:text to "Tanks: <b><color=green>GO</color></b>".
    else set data35:text to "Tanks: <b><color=red>NOGo</color></b>".

    if GD set data4:text to "Flight Director: <b><color=green>GO</color></b>".
    else set data4:text to "Flight Director: <b><color=red>NOGo</color></b>".

    if PollTimer < 0 {
        if HSRJet {
            set message3:text to "<size=13>HSR Jettison</size>".
        } else {
            set message3:text to "<size=13><b>NO</b> HSR Jettison</size>".
        }
        if PollTimer < -1.5 {
            set message0:text to "<b>Status:</b>".
            if GfC {
                set message1:text to "<color=green>GO</color> for Catch".
            } else {
                set message1:text to "<color=yellow>Offshore divert</color>".
            }
        }
    } else if PollTimer < 10 {
        set message3:text to "Poll ending in: <color=red>" + round(PollTimer) + "</color>s".
    } else if PollTimer < 20 {
        set message3:text to "Poll ending in: <color=yellow>" + round(PollTimer) + "</color>s".
    } else {
        set message3:text to "Poll ending in: " + round(PollTimer) + "s".
    }

    if cAbort {
        set message1:text to "<b><color=red>ABORT</color></b>".
    }
}

