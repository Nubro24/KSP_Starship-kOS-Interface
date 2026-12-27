wait until ship:unpacked.
unlock steering.
clearguis().
clearscreen.
set Scriptversion to "V3.6.1_Dev".


//<------------Telemtry Scale-------------->

set TScale to 1.

// 720p     -   0.67
// 1080p    -   1
// 1440p    -   1.33
// 2160p    -   2
//_________________________________________

set MissionName to "".


if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("MissionName") {
        set MissionName to L["MissionName"].
    }
}

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("highSplash") {
        set bHighSplashBool to L["highSplash"].
    }
    else set bHighSplashBool to false.
}
else set bHighSplashBool to false.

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


//---------------Self-Update--------------//



if homeconnection:isconnected {
    if config:arch {
        set config:arch to false.
        HUDTEXT("kOS start on archive setting turned off. Please reload the scene.. (no reverting!)", 30, 2, 20, red, false).
        shutdown.
    }
    switch to 0.
    if exists("1:starship.ksm") {
        if homeconnection:isconnected {
            HUDTEXT("Starting Interface..", 5, 2, 20, green, false).
            if open("0:starship.ks"):readall:string = open("1:/boot/starship.ks"):readall:string {}
            else {
                sas on.
                HUDTEXT("Receiving Flight Control Software Update..", 10, 2, 20, yellow, false).
                COMPILE "0:/starship.ks" TO "0:/starship.ksm".
                if homeconnection:isconnected {
                    copypath("0:starship.ks", "1:/boot/").
                    copypath("starship.ksm", "1:").
                    set core:BOOTFILENAME to "starship.ksm".
                    reboot.
                }
                else {
                    HUDTEXT("Connection lost during Update! Can't update Interface..", 10, 2, 20, red, false).
                }
            }
        }
        else {
            HUDTEXT("Connection lost during Update! Can't update Interface..", 10, 2, 20, red, false).
        }
    }
    else {
        HUDTEXT("Receiving Flight Control Software uplink..", 10, 2, 20, green, false).
        print "starship.ksm doesn't yet exist in boot.. creating..".
        COMPILE "0:/starship.ks" TO "0:/starship.ksm".
        copypath("0:starship.ks", "1:/boot/").
        copypath("starship.ksm", "1:").
        set core:BOOTFILENAME to "starship.ksm".
        reboot.
    }
}
else {
    HUDTEXT("No connection available! Can't check for updates..", 10, 2, 20, yellow, false).
    HUDTEXT("Starting Interface..", 5, 2, 20, green, false).
}



//---------------Telemetry GUI-----------------//

set runningprogram to "None".
set missionTimer to 0.
set HSRJetQuest to false.
set fullAuto to false.
set HideGUI to false.
set showTelemetry to true.
set LSCoords to ("0,0").
set SBTO to false.              // Single Burn To Orbit
set InsertionPlanned to false.
if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("InsertionPlanned") {
        set InsertionPlanned to L["InsertionPlanned"].
    }
} 
if missionTime > 0  set missionTimer to time:seconds - missionTime.
else if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("Launch Time") {
        set missionTimer to L["Launch Time"].
    }
}

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("Launch Coordinates") {
        set LSCoords to L["Launch Coordinates"].
    }
} 
set TgtLandingzone to latlng(LSCoords:split(",")[0]:toscalar,LSCoords:split(",")[1]:toscalar).

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("HideGUI") {
        set HideGUI to L["HideGUI"].
    }
} 

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("SBTO") {
        set SBTO to L["SBTO"].
    }
} 

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("showTelemetry") {
        set showTelemetry to L["showTelemetry"].
    }
} 

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("fullAuto") {
        set fullAuto to L["fullAuto"].
    }
} 

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("HSRJetQuest") {
        set HSRJetQuest to L["HSRJetQuest"].
    }
} 

set RadarAlt to 0.
set Hotstaging to false.
set ShipSubType to "None".
set AFTONLY to false.
set TargetOLM to false.
set ScreenRatioH to 1.


set TFinstalled to false.
for engines in ship:engines {
    if engines:hasmodule("TestFlightCore") {set TFinstalled to true. break.}
}
print "TestFlight installed: "+TFinstalled.
wait 0.2.
if TFinstalled {
    set LOIgnCha to 100.
    set SLIgnCha to 100.
    set VCIgnCha to 100.
    set BBIgnCha to 100.
    set LB1IgnCha to 100.
    set LB2IgnCha to 100.
    set ifIgnCha to 0.
    set ifIgnCha2 to 0.
}
else {
    set LOIgnCha to 98.5.
    set SLIgnCha to 99.
    set VCIgnCha to 99.
    set BBIgnCha to 98.
    set LB1IgnCha to 98.
    set LB2IgnCha to 98.
    set ifIgnCha to 0.02.
    set ifIgnCha2 to 0.1.
}


local VersionDisplay is GUI(100).
    set VersionDisplay:style:bg to "".
    local VersionDisplayLayout is VersionDisplay:addvlayout().
    local VersionDisplayLabel is VersionDisplayLayout:addlabel().
        set VersionDisplayLabel:style:wordwrap to false.
        set VersionDisplayLabel:style:align to "center".
        set VersionDisplayLabel:text to Scriptversion.
VersionDisplay:show().



local IgnitionChancesOpen is GUI(100).
    local IgnitionChances is IgnitionChancesOpen:addbutton().
        set IgnitionChances:toggle to true.
        set IgnitionChances:style:wordwrap to false.
        set IgnitionChances:style:align to "center".
        set IgnitionChances:text to "Flight Settings".


local sTelemetry is GUI(150).
    set sTelemetry:style:bg to "starship_img/telemetry_bg".
    set sTelemetry:skin:label:textcolor to white.
    set sTelemetry:skin:button:textcolor to white.
    set sTelemetry:skin:textfield:textcolor to white.
    set sTelemetry:skin:label:font to "Arial Bold".
    set sTelemetry:skin:button:font to "Arial Bold".
    set sTelemetry:skin:textfield:font to "Arial Bold".
local sAttitudeTelemetry is sTelemetry:addhlayout().
local BoosterSpace is sAttitudeTelemetry:addvlayout().
local sMissionTime is sAttitudeTelemetry:addvlayout().
local ShipAttitude is sAttitudeTelemetry:addvlayout().
local ShipStatus is sAttitudeTelemetry:addvlayout().
local ShipRaptors is sAttitudeTelemetry:addvlayout().
local bSpace is BoosterSpace:addlabel().
local missionTimeLabel is sMissionTime:addlabel().
    set missionTimeLabel:style:wordwrap to false.
    set missionTimeLabel:style:align to "center".
    set missionTimeLabel:text to "Startup".
local ClockHeader is sMissionTime:addlabel().
    set ClockHeader:style:align to "center".
    set ClockHeader:text to MissionName.
local sAttitude is ShipAttitude:addlabel().
    set sAttitude:style:bg to "starship_img/ship".
local sSpeed is ShipStatus:addbutton("<b>SPEED  </b>").
    set sSpeed:style:wordwrap to false.
    set sSpeed:style:bg to "".
    set sSpeed:style:align to "left".
    set sSpeed:style:hover:bg to sSpeed:style:normal:bg.
    set sSpeed:style:hover_on:bg to sSpeed:style:normal:bg.
    set sSpeed:style:active:bg to sSpeed:style:normal:bg.
    set sSpeed:style:active_on:bg to sSpeed:style:normal:bg.
    set sSpeed:style:focused:bg to sSpeed:style:normal:bg.
    set sSpeed:style:focused_on:bg to sSpeed:style:normal:bg.
local sAltitude is ShipStatus:addlabel("<b>ALTITUDE  </b>").
    set sAltitude:style:wordwrap to false.

local sLOX is ShipStatus:addhlayout().
local sLOXLabel is sLOX:addlabel("<b>LOX  </b>").
    set sLOXLabel:style:wordwrap to false.
local sLOXBorder is sLOX:addlabel("").
    set sLOXBorder:style:align to "CENTER".
    set sLOXBorder:style:bg to "starship_img/telemetry_fuel_bg".
local sLOXSlider is sLOX:addlabel().
    set sLOXSlider:style:align to "CENTER".
    set sLOXSlider:style:bg to "starship_img/telemetry_fuel".
local sLOXNumber is sLOX:addlabel("100%").
    set sLOXNumber:style:wordwrap to false.
    set sLOXNumber:style:align to "LEFT".

local sCH4 is ShipStatus:addhlayout().
local sCH4Label is sCH4:addlabel("<b>CH4  </b>").
    set sCH4Label:style:wordwrap to false.
local sCH4Border is sCH4:addlabel("").
    set sCH4Border:style:align to "CENTER".
    set sCH4Border:style:bg to "starship_img/telemetry_fuel_bg".
local sCH4Slider is sCH4:addlabel().
    set sCH4Slider:style:align to "CENTER".
    set sCH4Slider:style:bg to "starship_img/telemetry_fuel".
local sCH4Number is sCH4:addlabel("100%").
    set sCH4Number:style:wordwrap to false.
    set sCH4Number:style:align to "LEFT".

local sThrust is ShipStatus:addlabel("<b>THRUST  </b>").
    set sThrust:style:wordwrap to false.
local sEngines is ShipRaptors:addlabel().
    set sEngines:style:bg to "starship_img/ship0".
set sTelemetry:draggable to false.

CreateTelemetry().

function CreateTelemetry {

    set VersionDisplay:x to 0.
    set VersionDisplay:y to 36*TScale.
        set VersionDisplayLabel:style:width to 100*TScale.
        set VersionDisplayLabel:style:fontsize to 12*TScale.
    
    set IgnitionChancesOpen:x to 340*TScale.
    set IgnitionChancesOpen:y to 0.



    set sTelemetry:style:border:h to 10*TScale.
    set sTelemetry:style:border:v to 10*TScale.
    set sTelemetry:style:padding:v to 0.
    set sTelemetry:style:padding:h to 0.
    set sTelemetry:x to 0.
    set sTelemetry:y to -200*TScale.

    set bSpace:style:width to ScreenRatioH*860*TScale.

    set missionTimeLabel:style:margin:left to 0.
    set missionTimeLabel:style:margin:right to 120*TScale.
    set missionTimeLabel:style:margin:top to 80*TScale.
    set missionTimeLabel:style:width to 160*TScale.
    set missionTimeLabel:style:fontsize to 42*TScale.

    set ClockHeader:style:wordwrap to false.
    set ClockHeader:style:margin:left to 0.
    set ClockHeader:style:margin:right to 120*TScale.
    set ClockHeader:style:margin:top to 10*TScale.
    set ClockHeader:style:width to 160*TScale.
    set ClockHeader:style:fontsize to 24*TScale.

    set sAttitude:style:margin:left to 25*TScale.
    set sAttitude:style:margin:right to 25*TScale.
    set sAttitude:style:margin:top to 12*TScale.
    set sAttitude:style:width to 170*TScale.
    set sAttitude:style:height to 170*TScale.

    set sSpeed:style:margin:left to 43*TScale.
    set sSpeed:style:margin:top to 12*TScale.
    set sSpeed:style:width to 296*TScale.
    set sSpeed:style:fontsize to 28*TScale.

    set sAltitude:style:margin:left to 45*TScale.
    set sAltitude:style:margin:top to 2*TScale.
    set sAltitude:style:width to 296*TScale.
    set sAltitude:style:fontsize to 28*TScale.

    set sLOXLabel:style:margin:left to 50*TScale.
    set sLOXLabel:style:margin:top to 8*TScale.
    set sLOXLabel:style:width to 60*TScale.
    set sLOXLabel:style:fontsize to 18*TScale.

    set sLOXBorder:style:margin:left to 0*TScale.
    set sLOXBorder:style:margin:top to 18*TScale.
    set sLOXBorder:style:width to 190*TScale.
    set sLOXBorder:style:height to 8*TScale.
    set sLOXBorder:style:border:h to 4*(TScale^0.6).
    set sLOXBorder:style:border:v to 0*TScale.
    set sLOXBorder:style:overflow:left to 0*TScale.
    set sLOXBorder:style:overflow:right to 8*TScale.
    set sLOXBorder:style:overflow:bottom to 1*TScale.

    set sLOXSlider:style:margin:left to 0*TScale.
    set sLOXSlider:style:margin:top to 18*TScale.
    set sLOXSlider:style:width to 0*TScale.
    set sLOXSlider:style:height to 8*TScale.
    set sLOXSlider:style:border:h to 4*(TScale^0.6).
    set sLOXSlider:style:border:v to 0*TScale.
    set sLOXSlider:style:overflow:left to 200*TScale.
    set sLOXSlider:style:overflow:right to 0*TScale.
    set sLOXSlider:style:overflow:bottom to 1*TScale.

    set sLOXNumber:style:padding:left to 0*TScale.
    set sLOXNumber:style:margin:left to 10*TScale.
    set sLOXNumber:style:margin:top to 12*TScale.
    set sLOXNumber:style:width to 20*TScale.
    set sLOXNumber:style:fontsize to 12*TScale.
    set sLOXNumber:style:overflow:left to 80*TScale.
    set sLOXNumber:style:overflow:right to 0*TScale.
    set sLOXNumber:style:overflow:bottom to 0*TScale.

    set sCH4Label:style:margin:left to 50*TScale.
    set sCH4Label:style:margin:top to 4*TScale.
    set sCH4Label:style:width to 60*TScale.
    set sCH4Label:style:fontsize to 18*TScale.

    set sCH4Border:style:margin:left to 0*TScale.
    set sCH4Border:style:margin:top to 12*TScale.
    set sCH4Border:style:width to 190*TScale.
    set sCH4Border:style:height to 8*TScale.
    set sCH4Border:style:border:h to 4*(TScale^0.6).
    set sCH4Border:style:border:v to 0*TScale.
    set sCH4Border:style:overflow:left to 0*TScale.
    set sCH4Border:style:overflow:right to 8*TScale.
    set sCH4Border:style:overflow:bottom to 1*TScale.

    set sCH4Slider:style:margin:left to 0*TScale.
    set sCH4Slider:style:margin:top to 12*TScale.
    set sCH4Slider:style:width to 0*TScale.
    set sCH4Slider:style:height to 8*TScale.
    set sCH4Slider:style:border:h to 4*(TScale^0.6).
    set sCH4Slider:style:border:v to 0*TScale.
    set sCH4Slider:style:overflow:left to 200*TScale.
    set sCH4Slider:style:overflow:right to 0*TScale.
    set sCH4Slider:style:overflow:bottom to 1*TScale.

    set sCH4Number:style:padding:left to 0*TScale.
    set sCH4Number:style:margin:left to 10*TScale.
    set sCH4Number:style:margin:top to 7*TScale.
    set sCH4Number:style:width to 20*TScale.
    set sCH4Number:style:fontsize to 12*TScale.
    set sCH4Number:style:overflow:left to 80*TScale.
    set sCH4Number:style:overflow:right to 0*TScale.
    set sCH4Number:style:overflow:bottom to 0*TScale.

    set sThrust:style:margin:left to 45*TScale.
    set sThrust:style:margin:top to 10*TScale.
    set sThrust:style:width to 150*TScale.
    set sThrust:style:fontsize to 14*TScale.

    set sEngines:style:width to 180*TScale.
    set sEngines:style:height to 180*TScale.
    set sEngines:style:margin:top to 10*TScale.
    set sEngines:style:margin:left to 22*TScale.
    set sEngines:style:margin:right to 10*TScale.
    set sEngines:style:margin:bottom to 20*TScale.

}

set PositionError to vCrs(up:vector, north:vector).
set partsfound to false.
set ShipLanded to false.
set LandingBurnStarted to false.

when partsfound then {
    updateTelemetry().
    wait 0.02.
    preserve.
}


//------------Initial Setup-------------//

print "starting initial setup".
wait 1.

set RSS to false.
set KSRSS to false.
set STOCK to false.
set RESCALE to false.
set Methane to false.
set LF to false.
if bodyexists("Earth") {
    if body("Earth"):radius > 1600000 {
        set RSS to true.
        set planetpack to "RSS".
    }
    else {
        set KSRSS to true.
        set planetpack to "KSRSS".
        if body("Earth"):radius < 1500001 {
            set RESCALE to true.
            set planetpack to "Rescale".
        }
    }
}
else {
    if body("Kerbin"):radius > 1000000 {
        set KSRSS to true.
        set planetpack to "KSRSS".
        if body("Kerbin"):radius < 1500001 {
            set RESCALE to true.
            set planetpack to "Rescale".
        }
    }
    else {
        set STOCK to true.
        set planetpack to "Stock".
    }
}

set WaitTime to false.

set FuelUnitsToKg to 11 + (1/9).
when partsfound then 
    for res in sCMNTank:resources {
        if res:name = "LqdMethane" {
            set Methane to true.
            set FuelUnitsToKg to 2.09227666666667.
        }
        if res:name = "LiquidFuel" {
            set LF to true.
        }
    }


if ship:name:contains(" Real Size") and (RSS) {
    set ship:name to ship:name:replace(" Real Size", "").
}

set ShipType to "".
set BoosterType to "".
set bEngSet to false.
set sEngSetVac to false.
set sEngSet to false.
set FLflap to false.
set FRflap to false.
set ALflap to false.
set ARflap to false.
set FNBship to false.
set Phase1Min to -4.
set HotstageSwitch to false.


if core:part:hasmodule("FARPartModule") {
    set FAR to true.
    set FARValue to 1.
}
else {
    set FAR to false.
    set FARValue to 0.
}

//------------Configurables-------------//


set aoa to 62.
if RSS set aoa to 65.
set currentAoA to aoa.
set maxAoA to 90.


if RSS {         // Real Solar System
    set LandingAoA to 80.
    set MaxCargoToOrbit to 75000.
    set MaxReEntryCargoThickAtmo to 4500.
    set MaxIU to 200.
    set MaxReEntryCargoThinAtmo to 151000.
    set LaunchTimeSpanInSeconds to 510.
    set ShipHeight to 49.7.
    set BoosterMinPusherDistance to 0.48.
    set ShipMinPusherDistance to 1.12.
    set towerhgt to 96.
    set LaunchSites to lexicon("Launch Site", "28.549072,-80.655925").
    set DefaultLaunchSite to "28.549072,-80.655925".
    set LSCoords to ("28.549072,-80.655925").
    set FuelVentCutOffValue to 4200.
    set RollVector to heading(270,0):vector.
    set SafeAltOverLZ to 10000.  // Defines the Safe Altitude it should reach over the landing zone during landing on a moon.
    set OriginalTargetAp to 225000.
    set TargetAp to 225000.
    set RCSThrust to 100.
    set RCSBurnTimeLimit to 120.
    set VentRate to 180.55.
    when partsfound then {
        if Methane {
            set VentRate to 940.
            set FuelVentCutOffValue to FuelVentCutOffValue * 5.310536.
        }
        if core:part:name:contains("FNB") set FuelVentCutOffValue to FuelVentCutOffValue * 1.1.
        else if core:part:name:contains("SN") set FuelVentCutOffValue to FuelVentCutOffValue * 0.5.
    }
    set ArmsHeight to 138.16.
    set OrbitPrecision to 250.
    set RendezvousOrbitLeadFactor to 0.6.
    set Scale to 1.6.
    set TRJCorFactor to -2.
    if FAR {
        set TRJCorrection to -7. // The error between desired AoA and what AoA actually needs to be flown to follow this path.
        set aoa to aoa - TRJCorrection.
    }
    else {
        set TRJCorrection to -2.
    }
    set SLEThrust to 2130.
}
else if KSRSS {      // 2.5-2.7x scaled Kerbin
    set LandingAoA to 79.
    set MaxCargoToOrbit to 126000.
    set MaxReEntryCargoThickAtmo to 2500.
    set MaxIU to 100.
    set MaxReEntryCargoThinAtmo to 126000.
    set LaunchTimeSpanInSeconds to 360.
    set ShipHeight to 31.0.
    set BoosterMinPusherDistance to 0.3.
    set ShipMinPusherDistance to 0.7.
    set towerhgt to 60.
    if RESCALE and bodyexists("Kerbin") {
        set LaunchSites to lexicon("Launch Site", "-0.0970,-74.5833", "Dessert", "-6.5604,-143.95", "Woomerang", "45.2896,136.11", "Baikerbanur", "20.6635,-146.4210").
        set DefaultLaunchSite to "-0.0970,-74.5833".
        set LSCoords to ("-0.0970,-74.5833").
        set FuelVentCutOffValue to 1150.
    }
    else {
        set LaunchSites to lexicon("Launch Site", "28.497545,-80.535394").
        set DefaultLaunchSite to "28.497545,-80.535394".
        set LSCoords to ("28.497545,-80.535394").
        set FuelVentCutOffValue to 1150.
    }
    set RollVector to heading(242,0):vector.
    set SafeAltOverLZ to 5000.  // Defines the Safe Altitude it should reach over the landing zone during landing on a moon.
    set OriginalTargetAp to 125000.
    set TargetAp to 125000.
    set RCSThrust to 70.
    set RCSBurnTimeLimit to 180.
    set VentRate to 91.775.
    when partsfound then {
        if Methane {
            set VentRate to 488.
            set FuelVentCutOffValue to FuelVentCutOffValue * 5.310536.
        }
        if core:part:name:contains("FNB") set FuelVentCutOffValue to FuelVentCutOffValue * 1.1.
        else if core:part:name:contains("SN") set FuelVentCutOffValue to FuelVentCutOffValue * 0.5.
    }
    set ArmsHeight to 86.35.
    set OrbitPrecision to 150.
    set RendezvousOrbitLeadFactor to 0.6.
    set Scale to 1.
    set TRJCorFactor to -2.2.
    if FAR {
        set TRJCorrection to -15. // The error between desired AoA and what AoA actually needs to be flown to follow this path.
        set aoa to aoa - TRJCorrection.
    }
    else {
        set TRJCorrection to -2.
    }
    set SLEThrust to 555.
}
else {       // Stock Kerbin
    set LandingAoA to 79.
    set MaxCargoToOrbit to 77800.
    set MaxReEntryCargoThickAtmo to 2500.
    set MaxIU to 100.
    set MaxReEntryCargoThinAtmo to 77800.
    set LaunchTimeSpanInSeconds to 275.
    set ShipHeight to 31.0.
    set BoosterMinPusherDistance to 0.3.
    set ShipMinPusherDistance to 0.7.
    set towerhgt to 60.
    set LaunchSites to lexicon("Launch Site", "-0.0972,-74.5562", "Dessert", "-6.5604,-143.95", "Woomerang", "45.2896,136.11", "Baikerbanur", "20.6635,-146.4210").
    set DefaultLaunchSite to "-0.0972,-74.5562".
    set FuelVentCutOffValue to 1175.
    set RollVector to heading(270,0):vector.
    set SafeAltOverLZ to 2500.  // Defines the Safe Altitude it should reach over the landing zone during landing on a moon.
    set OriginalTargetAp to 75000.
    set TargetAp to 75000.
    set RCSThrust to 40.
    set RCSBurnTimeLimit to 120.
    set VentRate to 39.71.
    when partsfound then {
        if Methane {
            set VentRate to 198.
            set FuelVentCutOffValue to FuelVentCutOffValue * 5.310536.
        }
        if core:part:name:contains("FNB") set FuelVentCutOffValue to FuelVentCutOffValue * 1.2.
        else if core:part:name:contains("SN") set FuelVentCutOffValue to FuelVentCutOffValue * 0.5.
    }
    set ArmsHeight to 86.35.
    set OrbitPrecision to 100.
    set RendezvousOrbitLeadFactor to 0.6.
    set Scale to 1.
    set TRJCorFactor to -2.2.
    if FAR {
        set TRJCorrection to -15. // The error between desired AoA and what AoA actually needs to be flown to follow this path.
        set aoa to aoa - TRJCorrection.
    }
    else {
        set TRJCorrection to -2.
    }
    set SLEThrust to 555.
}

FindParts().


set BoosterAp to 35000.

set config:obeyhideui to false.

set Phase2 to false.
set deorbited to false.
set DeOrbitEngNr to 1. // Engine used for Single Engine DeOrbit Burn
set InsertEngNr to 1.  // Engine used for Orbital Insertion Burn (not SBTO)
set MZHeight to 60*Scale.
set SNStart to 41.  // Defines the first Serial Number when multiple ships are found and renaming is necessary.
set MaxTilt to 3.5.  // Defines maximum allowed slope for the Landing Zone Search Function
set maxstabengage to 0.  // Defines max closing of the stabilizers after landing.
set CPUSPEED to 1600.  // Defines cpu speed in lines per second.
set FWDFlapDefault to 60/(Scale^0.24).
set AFTFlapDefault to 64*(Scale^0.24).
// dynamic flap trim in the reentry: the mean pitch input shows the moment of the CoM vs the CoP (kOS has no CoP); the flap defaults take it over
// (+ pitch input = nose up = the ship tips forward -> fwd flaps out, aft flaps in by the same amount)
// a pitch input u deflects the flaps by u·authority [deg] (authority = 4th setflaps() argument), so the mean input ū is worth ū·authority of default shift
set FlapTrimPeriod to 10.   // [s]   averaging window, one trim step per window
set FlapTrimK      to 0.5.  // [-]   share of the estimated shift ū·authority taken per window (the steering integrator unloads in the meantime); a negative value reverses the direction
set FlapTrimStep   to 3.    // [deg] max trim step per window
set FlapTrimMax    to 15.   // [deg] max total trim
set FlapTrimDead   to 0.03. // [-]   mean pitch input below this: no step
set FlapTrimQMin   to 1.    // [kPa] no samples below this dynamic pressure
set FlapTrim       to 0.    // [deg] current trim (fwd + FlapTrim, aft - FlapTrim)
set FlapTrimArmed  to false.
set FlapTrimSum    to 0.
set FlapTrimN      to 0.
set FlapTrimT0     to 0.
set FlapLastFwd    to FWDFlapDefault.   // last setflaps() arguments, so a trim step re-applies the current phase (offset, deploy, authority)
set FlapLastAft    to AFTFlapDefault.
set FlapLastDeploy to 1.
set FlapLastAuth   to 30.
when partsfound then {
    if FNBship {
        set FWDFlapDefault to 60/(Scale^0.24).
        set AFTFlapDefault to 65.
    } else if ShipType:contains("Block1")  {
        set FWDFlapDefault to 60/(Scale^0.24).
        set AFTFlapDefault to 66.
    } else if ShipType:contains("Block2") {
        set FWDFlapDefault to 60/(Scale^0.24).
        set AFTFlapDefault to 66.
    }
}
set rcsRaptorBoundary to 80.  // Defines the custom burn boundary velocity where the ship will burn either RCS/Single Raptor below it or VAC Raptors above it.
set DynamicBanking to true.
set DBactive to false.
set PlotAoA to aoa.
set steeringmanager:pitchtorquefactor to 0.75.
set steeringmanager:yawtorquefactor to 0.75.
set steeringmanager:rolltorquefactor to 0.75.
set SRFPRGD to prograde.
lock GSVec to vxcl(up:vector, velocity:surface).



//---------Initial Program Variables-----------//



set startup to false.
set HSRJetQuest to false.
set config:ipu to CPUSPEED.
set NrOfGuisOpened to 0.
set exit to false.
set AbortLaunchInProgress to false.
set AbortLaunchComplete to false.
set LaunchComplete to false.
set LandSomewhereElse to false.
set currentdeltav to 0.
set ShipMass to 0.
set FuelMass to 1.
set TargetShip to false.
set FindNewTarget to false.
set executeconfirmed to 0.
set cancelconfirmed to 0.
set InhibitExecute to 1.
set InhibitCancel to 1.
set InhibitPages to 0.
set currVel to SHIP:VELOCITY:ORBIT.
set currTime to time:seconds.
set prevVel to SHIP:VELOCITY:ORBIT.
set prevACCTime to time:seconds.
set TimeSinceLastFullBGU to time:seconds.
set prevFanTime to time:seconds.
set prevTargetFindingTime to time:seconds - 4.
set PrevUpdateTime to TIME:SECONDS.
set prevCargoPageTime to time:seconds.
set TimeSinceLastSteering to time:seconds - 1.
set TimeSinceLastAttSteering to time:seconds - 1.
set prevattroll to 0.
set aoaChangeLow to false.
set aoaChangeHigh to false.
set DistanceToTarget to 6000.
SetPlanetData().
set prevattpitch to aoa.
set towerrot to 8.
set towerang to 0.
set towerpush to 0.7.
set towerpushfwd to 0.
set towerstab to 0.
set attroll to 0.
set attpitch to aoa.
set acc TO V(0, 0, 0).
set ApproachVector to v(0,0,0).
set ApproachUPVector to v(0,0,0).
set SecondsToCancelHorVelocity to 0.
set SteeringIsRunning to false.
set BGUisRunning to false.
set LandButtonIsRunning to false.
set LaunchButtonIsRunning to false.
set OrbitPageIsRunning to false.
set StatusPageIsRunning to false.
set EnginePageIsRunning to false.
set StatusBarIsRunning to false.
set AttitudeIsRunning to false.
set ClosingIsRunning to false.
set CargoPageIsRunning to false.
set CrewPageIsRunning to false.
set towerPageIsRunning to false.
set SettingCoordinatesInProgress to false.
set ManeuverPageIsRunning to false.
set AutodockingIsRunning to false.
set PerformingManeuver to false.
set ShipIsDocked to false.
set ShipType to "".
set CrewOnboard to false.
set EngineTogglesHidden to false.
set Refueling to false.
set NewTargetSet to false.
set BurnComplete to false.
set Logging to false.
set fan to false.
set FlapsYawEngaged to true.
set CargoBay to false.
set IdealRCS to 100.
set LiftOffTime to 0.
set PreviousAoAError to 0.
set AvailableLandingSpots to list(0, latlng(0,0), 0, 0, 0).
set TargetSelected to false.
set docked to false.
set OnOrbitalMount to false.
set ship:control:translation to v(0, 0, 0).
set LandingFacingVector to v(0, 0, 0).
set CargoMass to 0.
set CalculationsPerSecond to 0.
set prevCalcTime to time:seconds.
set PrevActiveStatus to KUniverse:activevessel.
set LZFinderCancelled to false.
set LastMessageSentTime to time:seconds.
set CancelVelocityHasStarted to false.
set LandingFacingVector to v(0, 0, 0).
set MaxAccel to 10.
set Launch180 to false.
set ShipWasDocked to false.
set StageSepComplete to false.
set DesiredAccel to 0.
set deltaV to 0.
set MaintainVS to false.
set myAzimuth to 90.
set targetpitch to 90.
set LaunchLabelIsRunning to false.
set MinFuel to 0.
set MaxFuel to 0.
set TwoVacEngineLanding to false.
set FourVacBrakingBurn to false.
set FinalDescentEngines to list().
set result to v(0, 0, 0).
set LandAtOLMisrunning to false.
set BoosterAlreadyExists to false.
set TowerAlreadyExists to false.
set OrbitBurnPitchCorrection to 0.
set ProgradeAngle to 0.
set SteeringError to 0.
set RelVelX to 0.
set RelVelY to 0.
set RelVelZ to 0.
set TimeSinceDock to 0.
set TimeSinceLastSteering to 0.
set TimeToOrbitCompletion to 0.
set FullTanks to true.
set AirlockStatus to false.
set DockingHatchStatus to false.
set CargoDoorStatus to false.
set HotStageTime to time:seconds.
set LngError to 0.
set LatError to 0.
set LngLatErrorList to list(0,0).
set t to time:seconds.
set ShipRot to 0.
set TowerHeadingVector to v(0,0,0).
set tLZ to time:seconds.
set CancelTime to 1.
set CancelDist to 1.
set Dist2LandProc to 1.
set LowCargoMass to false.
set HSRJet to false.
set Booster to "".
set DeltaVCheck to true.
set oldArms to false.
set twoSL to false.
set oneSL to false.
set shipThrust to 0.00001.
set angle to 75.
set speed to 12.
set lastAngle to angle.
set oldBooster to false.
set LngLatOffset to 0.
set cAbort to false.
set GfC to true.
set TMinusCountdown to 17.
set lowTWR to false.
set HAFTAp to 10000.
set ActiveRC to 0.
set ActiveSL to 0.
set LFShip to 0.
set LFShipCap to 0.
set PlotAoAset to false.
set yawctrl to 0.
set PadB to false.
set rAlt to 243000.
set InsertBurnComplete to false.


//---------------Finding Parts-----------------//

when NOT CORE:MESSAGES:EMPTY then {
    hudtext("Message",5,2,5,yellow,false).
    SET RECEIVED TO CORE:MESSAGES:POP.
    if RECEIVED:CONTENT = "Arms,true" {
        set oldArms to true.
        print "Old Arms".
    }
    else if RECEIVED:CONTENT = "Arms,false" {
        set oldArms to false.
        print "New Arms".
    }
}


function FindParts {
    wait 0.
    if ship:partsnamed("SEP.24.SHIP.PROTO.BODY"):length < 1 and (ship:partsnamed("SEP.23.SHIP.BODY"):length > 0 or ship:partsnamed("SEP.24.SHIP.CORE"):length > 0 or ship:partsnamed("SEP.26.SHIP.DOCKING.HARDWARE.M"):length > 0 or ship:partsnamed("SEP.26.SHIP.DOCKING.HARDWARE.F"):length > 0) if ship:dockingports[0]:haspartner and SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length = 0  and SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE"):length = 0  and SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE"):length = 0 {
        set ShipIsDocked to true.
    }
    else {
        set ShipIsDocked to false.
    }

    set Tank to Core:part.
    set sCMNTank to Core:part.

    set PartListStep to List(Tank).
    set ShipMassStep to Tank:mass.
    set SingleCenter to false.
    set SingleOuter to false.
    set CargoMassStep to 0.
    set CargoItems to 0.
    set CargoCoG to 0.
    set SLEnginesStep to List("","","").
    set SL to false.
    set Vac to false.
    set SLcount to 0.
    set Vaccount to 0.
    set VACEnginesStep to List("","","","","","").
    if Tank:name:contains("SEP.23.SHIP.DEPOT") {
        set ShipType to "Depot".
        set CargoMassStep to CargoMassStep + Tank:mass - Tank:drymass.
        if stock {
            set MaxCargoToOrbit to 291000.
            set RCSThrust to 80.
        }
        else if KSRSS {
            set MaxCargoToOrbit to 521000.
            set RCSThrust to 140.
        }
        else if RSS {
            set MaxCargoToOrbit to 1710000.
            set RCSThrust to 200.
        }
    }
    Treewalking(Core:part).
    function TreeWalking {
        parameter StartPart.
        for x in StartPart:children {
            if x:name:contains("SEP.23.BOOSTER.INTEGRATED") {}
            else if x:name:contains("SEP.25.BOOSTER.CORE") {}
            else if x:name:contains("SEP.26.BOOSTER.CORE") {}
            else if x:name:contains("Block.3.AFT") {}
            else if x:name:contains("Block.3.LOX") {}
            else if x:name:contains("Block.3.CMN") {}
            else if x:name:contains("Block.3.CH4") {}
            else if x:name:contains("Block.3.FWD") {}
            else if x:name:contains("FNB.BL1.BOOSTERLOX") {}
            else if x:name:contains("FNB.BL1.BOOSTERCMN") {}
            else if x:name:contains("FNB.BL1.BOOSTERCH4") {}
            else if x:name:contains("FNB.BL1.BOOSTERHSR") {}
            else if x:name:contains("FNB.BL1.BOOSTERCLUSTER") {}
            else if x:name:contains("FNB.BL3.BOOSTER") {}
            else if x:name:contains("FNB.BL3.BOOSTERAFT") {}
            else if x:name:contains("FNB.BL3.BOOSTERLOX") {}
            else if x:name:contains("FNB.BL3.BOOSTERCMN") {}
            else if x:name:contains("FNB.BL3.BOOSTERCH4") {}
            else if x:name:contains("FNB.BL3.BOOSTERFWD") {}
            else if x:name:contains("FNB.BL3.IHSR") {}
            else if x:name:contains("FNB.BL3.BOOSTERIHSR") {}
            else if x:name:contains("FNB.BL3.GRIDFIN") {}
            else if x:name:contains("SEP.23.BOOSTER.HSR") {}
            else if x:name:contains("SEP.25.BOOSTER.HSR") {}
            else if x:name:contains("FNB.R3.CLUSTER") {}
            else if x:name:contains("SEP.26.SHIP.DOCKING.HARDWARE.F") {
                set Bl3DckPort to x.
                set PortType to "Female".
            }
            else if x:name:contains("SEP.26.SHIP.DOCKING.HARDWARE.M") {
                set Bl3DckPort to x.
                set PortType to "Male".
            }
            else {
                if (x:name:contains("SEP.23.RAPTOR2.SL.RC") or x:name:contains("SEP.24.R1C") or x:name:contains("FNB.R3.CENTER") or x:name:contains("SEP.26.R3.SL.C")) and (x:parent:name:contains("SHIP") or x:parent:name:contains("LOX")) {
                    set SL to true.
                    set SLcount to SLcount + 1.
                }
                else if x:name:contains("SEP.23.RAPTOR.VAC") or x:name:contains("SEP.24.R1V") or x:name:contains("FNB.R3.VAC") or x:name:contains("SEP.26.R3.VAC") {
                    set Vac to true.
                    set Vaccount to Vaccount + 1.
                }
                else if x:name:contains("SEP.23.SHIP.AFT.LEFT") or x:name:contains("SEP.26.SHIP.AFT.LEFT") or x:name:contains("SEP.25.SHIP.AFT.LEFT") or x:name:contains("SEP.24.SHIP.AFT.LEFT.FLAP") or x:name:contains("SEP.24.SHIP.PROTO.AFT.LEFT") or x:name:contains("FNB.BL2.AFTLEFT") {
                    set ALflap to x.
                }
                else if x:name:contains("SEP.23.SHIP.AFT.RIGHT") or x:name:contains("SEP.26.SHIP.AFT.RIGHT") or x:name:contains("SEP.25.SHIP.AFT.RIGHT") or x:name:contains("SEP.24.SHIP.AFT.RIGHT.FLAP") or x:name:contains("SEP.24.SHIP.PROTO.AFT.RIGHT") or x:name:contains("FNB.BL2.AFTRIGHT") {
                    set ARflap to x.
                }
                else if x:name:contains("SEP.23.SHIP.FWD.LEFT") or x:name:contains("SEP.26.SHIP.FWD.LEFT") or x:name:contains("SEP.25.SHIP.FWD.LEFT") or x:name:contains("SEP.24.SHIP.FWD.LEFT.FLAP") or x:name:contains("VS.25.BL2.FLAP.LEFT") or x:name:contains("SEP.24.SHIP.PROTO.FWD.LEFT") or x:name:contains("FNB.BL2.FWDLEFT") {
                    set FLflap to x.
                }
                else if x:name:contains("SEP.23.SHIP.FWD.RIGHT") or x:name:contains("SEP.26.SHIP.FWD.RIGHT") or x:name:contains("SEP.25.SHIP.FWD.RIGHT") or x:name:contains("SEP.24.SHIP.FWD.RIGHT.FLAP") or x:name:contains("VS.25.BL2.FLAP.RIGHT") or x:name:contains("SEP.24.SHIP.PROTO.FWD.RIGHT") or x:name:contains("FNB.BL2.FWDRIGHT") {
                    set FRflap to x.
                }
                else if x:name:contains("SEP.24.SHIP.PROTO.NOSE") {
                    set HeaderTank to x.
                    set Nose to x.
                    set ShipType to "SN".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("FNB.BL2.HEADER") {
                    set HeaderTank to x.
                }
                else if x:name:contains("FNB.BL3.HEADER") {
                    set HeaderTank to x.
                }
                else if x:name:contains("SEP.23.SHIP.HEADER") {
                    set HeaderTank to x.
                }
				else if x:name:contains("SEP.24.SHIP.HEADER") {
                    set HeaderTank to x.
                }
                else if x:name:contains("SEP.23.SHIP.CARGO") and not x:name:contains("SEP.23.SHIP.CARGO.EXP") {
                    set Nose to x.
                    set ShipType to "Cargo".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
				else if x:name:contains("SEP.24.SHIP.NOSECONE") and not x:name:contains("SEP.24.SHIP.NOSECONE.EXP") {
                    set Nose to x.
                    set ShipType to "Block1".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.24.SHIP.CARGO") and not x:name:contains("SEP.24.SHIP.CARGO.EXP") {
                    set Nose to x.
                    set MaxCargoToOrbit to 66000/(Scale^0.5).
                    set ShipType to "Block1Cargo".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.24.SHIP.NOSECONE.EXP") {
                    set Nose to x.
                    set MaxCargoToOrbit to 65000/(Scale^0.5).
                    set ShipType to "Block1Exp".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.24.SHIP.CARGO.EXP") {
                    set Nose to x.
                    set MaxCargoToOrbit to 70000/(Scale^0.5).
                    set ShipType to "Block1CargoExp".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.24.SHIP.PEZ") and not x:name:contains("EXP") {
                    set Nose to x.
                    set MaxCargoToOrbit to 65000/(Scale^0.5).
                    set ShipType to "Block1PEZ".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.25.SHIP.PEZ") and not x:name:contains("EXP") {
                    set Nose to x.
                    set HeaderTank to x.
                    set MaxCargoToOrbit to 95000/(Scale^0.5).
                    set ShipType to "Block2PEZ".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.25.SHIP.CARGO") and not x:name:contains("EXP") {
                    set Nose to x.
                    set HeaderTank to x.
                    set MaxCargoToOrbit to 95000/(Scale^0.5).
                    set ShipType to "Block2Cargo".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.26.SHIP.PEZ") and not x:name:contains("EXP") {
                    set Nose to x.
                    set HeaderTank to x.
                    set MaxCargoToOrbit to 95000/(Scale^0.5).
                    set ShipType to "Block3PEZ".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.26.SHIP.CARGO") and not x:name:contains("EXP") {
                    set Nose to x.
                    set HeaderTank to x.
                    set MaxCargoToOrbit to 95000/(Scale^0.5).
                    set ShipType to "Block3Cargo".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
				else if x:name:contains("SEP.26.SHIP.NOSECONE") and not x:name:contains("SEP.26.SHIP.NOSECONE.EXP") {
                    set Nose to x.
                    set ShipType to "Block3".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("FNB.BL2.NC") and not x:name:contains("EXP") {
                    set Nose to x.
                    set MaxCargoToOrbit to 95000/(Scale^0.5).
                    set ShipType to "Block2PEZ".
                    set FNBship to true.
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("FNB.BL3.NC") and not x:name:contains("EXP") {
                    set Nose to x.
                    set MaxCargoToOrbit to 120000/(Scale^0.5).
                    set ShipType to "Block3PEZ".
                    set FNBship to true.
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("FNB.BL2.CH4") or x:name:contains("FNB.BL3.CH4") {
                    set sCH4Tank to x.
                    set FNBship to true.
                }
                else if x:name:contains("FNB.BL2.CMN") or x:name:contains("FNB.BL3.CMN") {
                    set sCMNTank to x.
                    set FNBship to true.
                }
                else if x:name:contains("SEP.24.SHIP.PEZ.EXP") {
                    set Nose to x.
                    set MaxCargoToOrbit to 68000.
                    set ShipType to "Block1PEZExp".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.23.SHIP.CREW") {
                    set Nose to x.
                    set ShipType to "Crew".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if x:name:contains("SEP.23.SHIP.TANKER") {
                    set Nose to x.
                    set ShipType to "Tanker".
                    set CargoMassStep to CargoMassStep + x:mass - x:drymass.
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                    if RSS {
                        set MaxCargoToOrbit to 150000.
                    } else if KSRSS {
                        set MaxCargoToOrbit to 97000.
                    } else {
                        set MaxCargoToOrbit to 79000.
                    }
                }
                else if x:name:contains("SEP.23.SHIP.CARGO.EXP") {
                    set Nose to x.
                    set ShipType to "Expendable".
                    set Nose:getmodule("kOSProcessor"):volume:name to "watchdog".
                }
                else if not (ShipType = "Tanker") {
                    set CargoMassStep to CargoMassStep + x:mass.
                    set CargoItems to CargoItems + 1.
                    set CargoCoG to CargoCoG + vdot(x:position - Tank:position, facing:forevector) * x:mass.
                }
                
                set ShipMassStep to ShipMassStep + (x:mass).
                PartListStep:add(x).
                Treewalking(x).
            }
        }
    }
    if defined HeaderTank {} 
    else if ship:partsnamed("FNB.BL2.NC"):length > 0 set HeaderTank to ship:partsnamed("FNB.BL2.NC")[0].
    else if ship:partsnamed("FNB.BL3.NC"):length > 0 set HeaderTank to ship:partsnamed("FNB.BL3.NC")[0].
    else if ship:partsnamed("SEP.25.SHIP.CARGO"):length > 0 set HeaderTank to ship:partsnamed("SEP.25.SHIP.CARGO")[0].
    else if ship:partsnamed("SEP.25.SHIP.PEZ"):length > 0 set HeaderTank to ship:partsnamed("SEP.25.SHIP.PEZ")[0].
    else if ship:partsnamed("SEP.24.SHIP.CARGO"):length > 0 set HeaderTank to ship:partsnamed("SEP.24.SHIP.CARGO")[0].
    else if ship:partsnamed("SEP.24.SHIP.PEZ"):length > 0 set HeaderTank to ship:partsnamed("SEP.24.SHIP.PEZ")[0].

    set SLStep to false.
    set VACStep to false.

    if SL and not sEngSet {
        set SL1 to false.
        set SL2 to false.
        set SL3 to false.
        for x in Tank:children {
            if x:parent:name:contains("SEP.24.SHIP.CORE") or x:parent:name:contains("SEP.25.SHIP.CORE") or x:parent:name:contains("SEP.26.SHIP.CORE") or x:parent:name:contains("SEP.23.SHIP.BODY") or x:parent:name:contains("SEP.24.SHIP.PROTO.BODY") or x:parent:name:contains("FNB.BL2.LOX") or x:parent:name:contains("FNB.BL3.LOX") {
                if x:name:contains("SEP.23.RAPTOR2.SL.RC") or x:name:contains("SEP.24.R1C") or x:name:contains("FNB.R3.CENTER") or x:name:contains("SEP.26.R3.SL.C") {
                    set partPos to x:position - Tank:position.
                    set compPos to Tank:facing:topvector.
                    if vAng(partPos, compPos) < 89 {
                        set SLEnginesStep[0] to x.
                        set SL1 to true.
                    }  
                    else {
                        set compPos to Tank:facing:starvector.
                        if vAng(partPos, compPos) < 89 {
                            set SLEnginesStep[1] to x.
                            set SL2 to true.
                        } 
                        else {
                            set compPos to -Tank:facing:starvector.
                            if vAng(partPos, compPos) < 89 {
                                set SLEnginesStep[2] to x.
                                set SL3 to true.
                            }
                        }
                    }
                }
            }
        }
        set SLcount to 0.
        if SL1 and SL2 and SL3 {
            set sEngSet to true.
            set SLStep to true.
        }
        else {
            if not SL1 set SLEnginesStep[0] to False.
            if not SL2 set SLEnginesStep[1] to False.
            if not SL3 set SLEnginesStep[2] to False.
            set SLStep to true.
        }
    } 
    else if not sEngSet {
        print("SLEngine count is wrong!").
        hudtext("SLEngine count is wrong! (" + SLcount + "/3)",10,2,18,red,false).
    }

    if Vac and Vaccount = 3 and not sEngSetVac {
        set VACEnginesStep to List("","","").
        set Vac1 to false.
        set Vac2 to false.
        set Vac3 to false.
        for x in Tank:children {
            if x:parent:name:contains("SEP.24.SHIP.CORE") or x:parent:name:contains("SEP.25.SHIP.CORE") or x:parent:name:contains("SEP.26.SHIP.CORE") or x:parent:name:contains("SEP.23.SHIP.BODY") or x:parent:name:contains("FNB.BL2.LOX") or x:parent:name:contains("FNB.BL3.LOX") {
                if x:name:contains("SEP.23.RAPTOR.VAC") or x:name:contains("FNB.R3.VAC") or x:name:contains("SEP.26.R3.VAC") {
                    set partPos to x:position - Tank:position.
                    set compPos to -Tank:facing:topvector.
                    if vAng(partPos, compPos) < 89 {
                        set VACEnginesStep[0] to x.
                        set Vac1 to true.
                    }  
                    else {
                        set compPos to Tank:facing:starvector.
                        if vAng(partPos, compPos) < 89 {
                            set VACEnginesStep[1] to x.
                            set Vac2 to true.
                        } 
                        else {
                            set compPos to -Tank:facing:starvector.
                            if vAng(partPos, compPos) < 89 {
                                set VACEnginesStep[2] to x.
                                set Vac3 to true.
                            }
                        }
                    }
                }
            }
        }
        set Vaccount to 0.
        if Vac1 and Vac2 and Vac3 {
            set sEngSetVac to true.
            set VACStep to true.
        }
        else {
            if not Vac1 set VACEnginesStep[0] to False.
            if not Vac2 set VACEnginesStep[1] to False.
            if not Vac3 set VACEnginesStep[2] to False.
            set VACStep to true.
        }
    } 
    else if Vac and Vaccount = 6 and not sEngSetVac {
        set Vac1 to false.
        set Vac2 to false.
        set Vac3 to false.
        set Vac4 to false.
        set Vac5 to false.
        set Vac6 to false.
        for x in Tank:children {
            if x:parent:name:contains("SEP.24.SHIP.CORE") or x:parent:name:contains("SEP.25.SHIP.CORE") or x:parent:name:contains("SEP.26.SHIP.CORE") or x:parent:name:contains("SEP.23.SHIP.BODY") or x:parent:name:contains("FNB.BL2.LOX") or x:parent:name:contains("FNB.BL3.LOX") {
                if x:name:contains("SEP.23.RAPTOR.VAC") or x:name:contains("FNB.R3.VAC") or x:name:contains("SEP.26.R3.VAC") {
                    set partPos to vxcl(Tank:facing:forevector,x:position - Tank:position).
                    set compPos to -Tank:facing:starvector.
                    if vAng(partPos, compPos) < 10 {
                        set VACEnginesStep[0] to x.
                        set Vac1 to true.
                    }  
                    else {
                        set compPos to -Tank:facing:starvector - 2*Tank:facing:topvector.
                        if vAng(partPos, compPos) < 10 {
                            set VACEnginesStep[1] to x.
                            set Vac2 to true.
                        } 
                        else {
                            set compPos to Tank:facing:starvector - 2*Tank:facing:topvector.
                            if vAng(partPos, compPos) < 10 {
                                set VACEnginesStep[2] to x.
                                set Vac3 to true.
                            }
                            else {
                                set compPos to Tank:facing:starvector.
                                if vAng(partPos, compPos) < 10 {
                                    set VACEnginesStep[3] to x.
                                    set Vac4 to true.
                                }
                                else {
                                    set compPos to Tank:facing:starvector + 2*Tank:facing:topvector.
                                    if vAng(partPos, compPos) < 10 {
                                        set VACEnginesStep[4] to x.
                                        set Vac5 to true.
                                    }
                                    else {
                                        set compPos to -Tank:facing:starvector + 2*Tank:facing:topvector.
                                        if vAng(partPos, compPos) < 10 {
                                            set VACEnginesStep[5] to x.
                                            set Vac6 to true.
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        set Vaccount to 0.
        if Vac1 and Vac2 and Vac3 and Vac4 and Vac5 and Vac6 {
            set sEngSetVac to true.
            set VACStep to true.
        }
        else {
            if not Vac1 set VACEnginesStep[0] to False.
            if not Vac2 set VACEnginesStep[1] to False.
            if not Vac3 set VACEnginesStep[2] to False.
            if not Vac4 set VACEnginesStep[3] to False.
            if not Vac5 set VACEnginesStep[4] to False.
            if not Vac6 set VACEnginesStep[5] to False.
            set VACStep to true.
        }
    } 
    else if not sEngSetVac and ship:partsnamed("SEP.24.SHIP.PROTO.NOSE"):length = 0 and ship:partsnamed("SEP.24.SHIP.PROTO.BODY"):length = 0 {
        print("VACEngine count is wrong!").
        hudtext("VACEngine count is wrong! (" + Vaccount + "; needs 3 or 6)",10,2,18,red,false).
    }

    if SLStep {
        set SLEngines to SLEnginesStep.
        set SLStep to false.
    } 
    if VACStep {
        set VACEngines to VACEnginesStep.
        set VACStep to false.
    } 
    if defined VACEngines {} else {set VACEngines to list(False,False,False).}
    set NrOfVacEngines to VACEngines:length.
    set ShipMass to ShipMassStep * 1000.
    set CargoMass to CargoMassStep * 1000.
    set PartList to PartListStep.
    set NrofCargoItems to CargoItems.
    set CargoCG to CargoCoG.

    for res in ship:resources {
        if res:name = "LiquidFuel" {
            set LFcap to res:capacity.
        }
        if res:name = "LqdMethane" {
            set LFcap to res:capacity.
        }
        if res:name = "Oxidizer" {
            set Oxcap to res:capacity.
        }
        if res:name = "ElectricCharge" {
            set ELECcap to res:capacity.
        }
    }
    wait 0.01.
    if FLflap = "false" and FRflap = "false" set AFTONLY to true.
    print "Aft Flaps only: "+AFTONLY.

    if SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length > 0 {
        set oldBooster to true.
        set Boosterconnected to true.
        set BoosterType to "Block0".
        set sAltitude:style:textcolor to grey.
        set sSpeed:style:textcolor to grey.
        set sLOXLabel:style:textcolor to grey.
        set sLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
        set sCH4Label:style:textcolor to grey.
        set sCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
        set sThrust:style:textcolor to grey.
        set BoosterEngines to SHIP:PARTSNAMED("SEP.23.BOOSTER.CLUSTER").
        set GridFins to SHIP:PARTSNAMED("SEP.23.BOOSTER.GRIDFIN").
        if SHIP:PARTSNAMED("SEP.23.BOOSTER.HSR"):length > 0 set HSR to SHIP:PARTSNAMED("SEP.23.BOOSTER.HSR").
        set BoosterCore to SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED").
        set bLOXTank to SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED").
        set bCH4Tank to SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED").
        set bCMNDome to SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED").
        set bFWDDome to SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED").
        if BoosterCore:length > 0 {
            set BoosterCore[0]:getmodule("kOSProcessor"):volume:name to "Booster".
            print(round(BoosterCore[0]:drymass)).
            if round(BoosterCore[0]:drymass) = 55 and not (RSS) or round(BoosterCore[0]:drymass) = 80 and RSS {
                set BoosterCorrectVariant to true.
            }
            else {
                set BoosterCorrectVariant to true.
            }
            if ShipType = "Depot" {
                sendMessage(processor(volume("Booster")),"Depot").
            }
            sendMessage(processor(volume("Booster")), "ShipDetected").
        }
        set sTelemetry:style:bg to "starship_img/telemetry_bg_".
        set missionTimeLabel:text to "".
    } else if ship:partsnamed("SEP.25.BOOSTER.CORE"):length > 0 {
        set Boosterconnected to true.
        set BoosterType to "Block2".
        set sAltitude:style:textcolor to grey.
        set sSpeed:style:textcolor to grey.
        set sLOXLabel:style:textcolor to grey.
        set sLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
        set sCH4Label:style:textcolor to grey.
        set sCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
        set sThrust:style:textcolor to grey.
        set BoosterEngines to SHIP:PARTSNAMED("SEP.25.BOOSTER.CLUSTER").
        set GridFins to SHIP:PARTSNAMED("SEP.25.BOOSTER.GRIDFIN").
        if ship:partsnamed("SEP.25.BOOSTER.HSR"):length > 0 set HSR to SHIP:PARTSNAMED("SEP.25.BOOSTER.HSR").
        else if ship:partsnamed("VS.25.HSR.BL3"):length > 0 set HSR to SHIP:PARTSNAMED("VS.25.HSR.BL3").
        set BoosterCore to SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE").
        set bLOXTank to SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE").
        set bCH4Tank to SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE").
        set bCMNDome to SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE").
        set bFWDDome to SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE").
        if BoosterCore:length > 0 {
            set BoosterCore[0]:getmodule("kOSProcessor"):volume:name to "Booster".
            //print(round(BoosterCore[0]:drymass)).
            if round(BoosterCore[0]:drymass) = 55 and not (RSS) or round(BoosterCore[0]:drymass) = 80 and RSS {
                set BoosterCorrectVariant to true.
            }
            else {
                set BoosterCorrectVariant to true.
            }
            if ShipType = "Depot" {
                sendMessage(processor(volume("Booster")),"Depot").
            }
            sendMessage(processor(volume("Booster")), "ShipDetected").
        }
        set sTelemetry:style:bg to "starship_img/telemetry_bg_".
        set missionTimeLabel:text to "".
        print(BoosterCore[0]:mass).
    } else if ship:partsnamed("SEP.26.BOOSTER.CORE"):length > 0 {
        set Boosterconnected to true.
        set BoosterType to "Block3".
        set sAltitude:style:textcolor to grey.
        set sSpeed:style:textcolor to grey.
        set sLOXLabel:style:textcolor to grey.
        set sLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
        set sCH4Label:style:textcolor to grey.
        set sCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
        set sThrust:style:textcolor to grey.
        if SHIP:PARTSNAMED("SEP.26.BOOSTER.CLUSTER"):length > 0 set BoosterEngines to SHIP:PARTSNAMED("SEP.26.BOOSTER.CLUSTER").
        else { 
            set BoosterEngines to SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE").
            set BoosterSingleEngines to true.
        }
        set GridFins to SHIP:PARTSNAMED("SEP.26.BOOSTER.GRIDFIN").
        set HSR to SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE").
        set BoosterCore to SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE").
        set bLOXTank to SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE").
        set bCH4Tank to SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE").
        set bCMNDome to SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE").
        set bFWDDome to SHIP:PARTSNAMED("SEP.26.BOOSTER.CORE").
        if BoosterCore:length > 0 {
            set BoosterCore[0]:getmodule("kOSProcessor"):volume:name to "Booster".
            //print(round(BoosterCore[0]:drymass)).
            if round(BoosterCore[0]:drymass) = 55 and not (RSS) or round(BoosterCore[0]:drymass) = 80 and RSS {
                set BoosterCorrectVariant to true.
            }
            else {
                set BoosterCorrectVariant to true.
            }
            if ShipType = "Depot" {
                sendMessage(processor(volume("Booster")),"Depot").
            }
            sendMessage(processor(volume("Booster")), "ShipDetected").
        }
        set sTelemetry:style:bg to "starship_img/telemetry_bg_".
        set missionTimeLabel:text to "".
        print(BoosterCore[0]:mass).
    } else if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 {
        set Boosterconnected to true.
        set BoosterType to "Block1".
        set sAltitude:style:textcolor to grey.
        set sSpeed:style:textcolor to grey.
        set sLOXLabel:style:textcolor to grey.
        set sLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
        set sCH4Label:style:textcolor to grey.
        set sCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
        set sThrust:style:textcolor to grey.
        if SHIP:PARTSNAMED("FNB.BL1.BOOSTERCLUSTER"):length > 0 set BoosterEngines to SHIP:PARTSNAMED("FNB.BL1.BOOSTERCLUSTER").
        else { 
            set BoosterEngines to SHIP:PARTSNAMED("FNB.BL1.BOOSTERLOX").
            set BoosterSingleEngines to true.
        }
        set GridFins to SHIP:PARTSNAMED("FNB.BL1.BOOSTERGRIDFIN").
        if SHIP:PARTSNAMED("FNB.BL1.BOOSTERHSR"):length > 0 set HSR to SHIP:PARTSNAMED("FNB.BL1.BOOSTERHSR").
        set BoosterCore to SHIP:PARTSNAMED("FNB.BL1.BOOSTERLOX").
        set bLOXTank to SHIP:PARTSNAMED("FNB.BL1.BOOSTERLOX").
        set bCH4Tank to SHIP:PARTSNAMED("FNB.BL1.BOOSTERCH4").
        set bCMNDome to SHIP:PARTSNAMED("FNB.BL1.BOOSTERCMN").
        set bFWDDome to SHIP:PARTSNAMED("FNB.BL1.BOOSTERCH4").
        if BoosterCore:length > 0 {
            set BoosterCore[0]:getmodule("kOSProcessor"):volume:name to "Booster".
            //print(round(BoosterCore[0]:drymass)).
            if round(BoosterCore[0]:drymass) = 55 and not (RSS) or round(BoosterCore[0]:drymass) = 80 and RSS {
                set BoosterCorrectVariant to true.
            }
            else {
                set BoosterCorrectVariant to true.
            }
            if ShipType = "Depot" {
                sendMessage(processor(volume("Booster")),"Depot").
            }
            sendMessage(processor(volume("Booster")), "ShipDetected").
        }
        set sTelemetry:style:bg to "starship_img/telemetry_bg_".
        set missionTimeLabel:text to "".
        print(BoosterCore[0]:mass).
    } else if ship:partsnamed("FNB.BL3.BOOSTERLOX"):length > 0 {
        set Boosterconnected to true.
        set BoosterType to "Block3".
        set sAltitude:style:textcolor to grey.
        set sSpeed:style:textcolor to grey.
        set sLOXLabel:style:textcolor to grey.
        set sLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
        set sCH4Label:style:textcolor to grey.
        set sCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
        set sThrust:style:textcolor to grey.
        if SHIP:PARTSNAMED("FNB.R3.CLUSTER"):length > 0 set BoosterEngines to SHIP:PARTSNAMED("FNB.R3.CLUSTER").
        else { 
            set BoosterEngines to SHIP:PARTSNAMED("FNB.BL3.BOOSTERLOX").
            set BoosterSingleEngines to true.
        }
        set GridFins to SHIP:PARTSNAMED("FNB.BL3.BOOSTERFIN").
        set HSR to SHIP:PARTSNAMED("FNB.BL3.BOOSTERIHSR").
        set BoosterCore to SHIP:PARTSNAMED("FNB.BL3.BOOSTERLOX").
        set bLOXTank to SHIP:PARTSNAMED("FNB.BL3.BOOSTERLOX").
        set bCH4Tank to SHIP:PARTSNAMED("FNB.BL3.BOOSTERCH4").
        set bCMNDome to SHIP:PARTSNAMED("FNB.BL3.BOOSTERCMN").
        set bFWDDome to SHIP:PARTSNAMED("FNB.BL3.BOOSTERFWD").
        if BoosterCore:length > 0 {
            set BoosterCore[0]:getmodule("kOSProcessor"):volume:name to "Booster".
            //print(round(BoosterCore[0]:drymass)).
            if round(BoosterCore[0]:drymass) = 55 and not (RSS) or round(BoosterCore[0]:drymass) = 80 and RSS {
                set BoosterCorrectVariant to true.
            }
            else {
                set BoosterCorrectVariant to true.
            }
            if ShipType = "Depot" {
                sendMessage(processor(volume("Booster")),"Depot").
            }
            sendMessage(processor(volume("Booster")), "ShipDetected").
        }
        set sTelemetry:style:bg to "starship_img/telemetry_bg_".
        set missionTimeLabel:text to "".
        print(BoosterCore[0]:mass).
    } else if ship:partsnamed("FNB.BL3.BOOSTER"):length > 0 {
        set Boosterconnected to true.
        set BoosterType to "Block3".
        set sAltitude:style:textcolor to grey.
        set sSpeed:style:textcolor to grey.
        set sLOXLabel:style:textcolor to grey.
        set sLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
        set sCH4Label:style:textcolor to grey.
        set sCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
        set sThrust:style:textcolor to grey.
        if SHIP:PARTSNAMED("FNB.R3.CLUSTER"):length > 0 set BoosterEngines to SHIP:PARTSNAMED("FNB.R3.CLUSTER").
        else { 
            set BoosterEngines to SHIP:PARTSNAMED("FNB.BL3.BOOSTER").
            set BoosterSingleEngines to true.
        }
        set GridFins to SHIP:PARTSNAMED("FNB.BL3.GRIDFIN").
        set HSR to SHIP:PARTSNAMED("FNB.BL3.IHSR").
        set BoosterCore to SHIP:PARTSNAMED("FNB.BL3.BOOSTER").
        set bLOXTank to SHIP:PARTSNAMED("FNB.BL3.BOOSTER").
        set bCH4Tank to SHIP:PARTSNAMED("FNB.BL3.BOOSTER").
        set bCMNDome to SHIP:PARTSNAMED("FNB.BL3.BOOSTER").
        set bFWDDome to SHIP:PARTSNAMED("FNB.BL3.BOOSTER").
        if BoosterCore:length > 0 {
            set BoosterCore[0]:getmodule("kOSProcessor"):volume:name to "Booster".
            //print(round(BoosterCore[0]:drymass)).
            if round(BoosterCore[0]:drymass) = 55 and not (RSS) or round(BoosterCore[0]:drymass) = 80 and RSS {
                set BoosterCorrectVariant to true.
            }
            else {
                set BoosterCorrectVariant to true.
            }
            if ShipType = "Depot" {
                sendMessage(processor(volume("Booster")),"Depot").
            }
            sendMessage(processor(volume("Booster")), "ShipDetected").
        }
        set sTelemetry:style:bg to "starship_img/telemetry_bg_".
        set missionTimeLabel:text to "".
        print(BoosterCore[0]:mass).
    }
    else {
        set Boosterconnected to false.
        if not runningprogram = "LAUNCH" {
            set sTelemetry:style:bg to "starship_img/telemetry_bg".
        }

    }

    if Boosterconnected and not Hotstaging and not bEngSet {
        if BoosterEngines[0]:children:length > 1 and ( BoosterEngines[0]:children[0]:name:contains("SEP.24.R1C") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RB") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.B") 
            or BoosterEngines[0]:children[0]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[0]:name:contains("FNB.R3.BOOSTER") 
            or BoosterEngines[0]:children[1]:name:contains("SEP.24.R1C") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RB")
            or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.B")
            or BoosterEngines[0]:children[1]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[1]:name:contains("FNB.R3.BOOSTER") or BoosterEngines[0]:children[0]:title:contains("Nagata") )  {
            set BoosterSingleEngines to true.
            set BoosterSingleEnginesRB to list().
            set BoosterSingleEnginesRC to list().
            set x to 1.
            until x > 33 or not Boosterconnected {
                if ship:partstagged(x:tostring):length > 0 {
                    if x < 14 BoosterSingleEnginesRC:insert(x-1,ship:partstagged(x:tostring)[0]).
                    else BoosterSingleEnginesRB:insert(x-14,ship:partstagged(x:tostring)[0]).
                }
                else {
                    if x < 14 BoosterSingleEnginesRC:insert(x-1, False). 
                    else BoosterSingleEnginesRB:insert(x-14, False).
                }
                set x to x + 1.
            }
        } 
        else {
            set BoosterSingleEngines to false.
        }
        set bEngSet to true.
        print "bEngines set.. SingleEng.:" + BoosterSingleEngines.
    }

    if ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
        set OnOrbitalMount to True.
        set OLM to ship:partstitled("Starship Orbital Launch Mount")[0].
        set OLM:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
        set TowerBase to ship:partstitled("Starship Orbital Launch Integration Tower Base")[0].
        set TowerCore to ship:partstitled("Starship Orbital Launch Integration Tower Core")[0].
        //set TowerTop to ship:partstitled("Starship Orbital Launch Integration Tower Rooftop")[0].
        if ship:partstitled("Starship Quick Disconnect Arm"):length > 0 set SQD to ship:partstitled("Starship Quick Disconnect Arm")[0].
        else hudtext("Your Tower is missing the SQD",10,2,18,red,false).
        if ship:partstitled("Water Cooled Steel Plate"):length > 0 set SteelPlate to ship:partstitled("Water Cooled Steel Plate")[0].
        else hudtext("Your OLM is missing the Water Cooled Steel Plate",10,2,18,red,false).
        Set Mechazilla to ship:partsnamed("SLE.SS.OLIT.MZ")[0].
        sendMessage(processor(volume("OrbitalLaunchMount")), "getArmsVersion").
        if RSS {
            set ArmsHeight to (Mechazilla:position - ship:body:position):mag - SHIP:BODY:RADIUS - ship:geoposition:terrainheight + 12.
        }
        else {
            set ArmsHeight to (Mechazilla:position - ship:body:position):mag - SHIP:BODY:RADIUS - ship:geoposition:terrainheight + 7.5.
        }
        //SaveToSettings("ArmsHeight", ArmsHeight).
        set StackMass to ship:mass - OLM:Mass - TowerBase:mass - TowerCore:mass - Mechazilla:mass.
        print("Stack mass: " + StackMass).
        print(ship:mass).
    }
    else if ship:partsnamed("OLM.B2"):length > 0 {
        set OnOrbitalMount to True.
        set OLM to ship:partsnamed("OLM.B2")[0].
        set OLM:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
        if ship:partsnamed("PadB.Chopsticks"):length > 0 set Mechazilla to ship:partsnamed("PadB.Chopsticks")[0].
        else if ship:partsnamed("SLE.SS.OLIT.MZ"):length > 0 set Mechazilla to ship:partsnamed("SLE.SS.OLIT.MZ")[0].
        else print "NO supported CHOPSTICKS FOUND!".
        set TowerCore to ship:partsnamed("OLIT.2")[0].
        if ship:partsnamed("Sqd.2"):length > 0 {
            set SQD to ship:partsnamed("Sqd.2")[0].
        }
        set SteelPlate to ship:partsnamed("OLM.B2")[0].
        set PadB to true.
        sendMessage(processor(volume("OrbitalLaunchMount")), "getArmsVersion").
        if RSS {
            set ArmsHeight to (Mechazilla:position - ship:body:position):mag - SHIP:BODY:RADIUS - ship:geoposition:terrainheight + 12.
        }
        else {
            set ArmsHeight to (Mechazilla:position - ship:body:position):mag - SHIP:BODY:RADIUS - ship:geoposition:terrainheight + 7.5.
        }
        //SaveToSettings("ArmsHeight", ArmsHeight).
        set StackMass to ship:mass - OLM:Mass - TowerCore:mass - Mechazilla:mass.
        print("Stack mass: " + StackMass).
        print(ship:mass).
        set curMod to 0.
        for DelugeMod in OLM:modules {
            if DelugeMod = "ModuleEnginesFX" {
                if OLM:getmodulebyindex(curMod):gethiddenfield("runningEffectName") = "running_trench" set Trenchmod to curMod.
                if OLM:getmodulebyindex(curMod):gethiddenfield("runningEffectName") = "running_deluge" set TopDeckmod to curMod.
            }
            if DelugeMod = "DualEngineModule" set DSSmod to curMod.
            if DelugeMod = "ModuleEngines" and OLM:getmodulebyindex(curMod):gethiddenfield("engineID") = "Trench Effect" set Plumemod to curMod.
            set curMod to curMod + 1.
        }
        print DSSmod.
        print Plumemod.
        print Trenchmod.
        print TopDeckmod.
    }
    else {
        set OnOrbitalMount to False.
        set OLM to false.
        set StackMass to ship:mass.
        //print("Stack mass (no OLM found): " + StackMass).
    }
    set partsfound to true.
}


//-------------Initial Program Start-Up--------------------//


//-------------  Reentry Trajectory Prediction ---------------------

set reVAoASw       to 280*Scale.

//-------------  Reentry Steering Controller ---------------------

set rsWMax   to 6/Scale.      // [deg/s]   max pitch/yaw rate
set rsWMaxR  to 2/Scale^0.5.      // [deg/s]   max roll rate
set rsAlphaB to 0.85/Scale^2.    // [deg/s²]  usable braking acceleration (braking curve)
set rsKth to 0.06*Scale^0.3.    // [1/deg] direct angle stiffness outside the bellyflop
set rsTs  to 6.       // [s]       settling time near the target
set rsAlphaTune to 1.0.   // [deg/s² per full input] authority at which rsKw was tuned
set rsKqMin     to 0.6.   // [-] lowest gain scaling at high q (0.5 let the AoA lag its command by up to 3.3° in the bellyflop, Dec-13 Stock: +110 m long)
set rsELin   to 8.     // [deg] angle term and integrator only act inside this error
set rsIRange to 8.     // [deg]
set rsKw     to 0.18.           // [1/(deg/s)] rate loop pitch/yaw
set rsKwR    to 0.08.         // [1/(deg/s)] rate loop roll
set rsKi     to 0.006.        // [1/(deg·s)] trim integrator
set rsKiR    to 0.004.        // [1/(deg·s)] roll trim integrator
set rsTauLag to 0.5.   // [s] total delay from input to effect (one knob)
set rsTauA   to 0.1.    // [s] filter on the angular acceleration
set rsPeriod to 0.04.   // [s] multiple of the physics tick
set rsTsB     to 5.           // [s]       settling time in the bellyflop 
set rsAlphaBB to 1.2/Scale^2.   // [deg/s²]  braking acceleration in the bellyflop
set rsWMaxB   to 5/Scale.     // [deg/s]   max rate in the bellyflop
set rsKqMax   to 1.   // [-]       max gain increase at low dynamic pressure
set rsIRange  to 12.     // [deg]     integrator only below this error
set rsIMax    to 0.8.    // [-]       max trim input
set rsSlew  to 2.4.       // [1/s]    max change of the control input per second
set rsTauU  to 0.2.     // [s]      output smoothing
set rsRollRange to 42.  // [deg] roll position control only below this pointing error
set rsTauW to 0.1.      // [s]   body-rate filter
set rsKthB to 0.09.    // [1/deg]     direct stiffness in the bellyflop
set rsKiB  to 0.012.    // [1/(deg·s)] trim integrator in the bellyflop
set rsKwB    to 0.32.    // [1/(deg/s)] rate loop pitch/yaw in the bellyflop (more damping than rsKw)
set rsTauLagB to 0.65.   // [s]   input-to-effect delay assumed in the bellyflop (prediction horizon)
set rsKFF    to 0.1.      // [-]   feed-forward of the target's own rotation rate outside the bellyflop (0 = off)
set rsKFFB   to 0.9.      // [-]   ... in the bellyflop (1 = follow a moving target without lag)
set rsFFJump to 3.      // [deg] a target step larger than this is a jump, not motion (no feed-forward)
set rsTauFF  to 0.4.    // [s]   filter of the measured target rate (smooths the 5 Hz target steps)
set rsBfBlendT to 3.    // [s]   the controller gains move from the normal set to the bellyflop set (and back) over this time instead of jumping
set rsBfW    to 0.      // [-]   0 = normal gains, 1 = bellyflop gains
set rsKqLog  to 1.      // [-]   log: gain scaling by the measured authority
set rsAlphaTuneR to 12.5. // [deg/s² per full input] roll: above this measured roll authority the roll rate gain is scaled down (rsKwR·authority stays <= 1 /s)
set rsKqMinR     to 0.15. // [-]   lowest roll gain scaling (Dec-13 Stock: roll inputs +/-50% from 14.6 to 7 km with the fixed gain)
set rsKqRLog     to 1.    // [-]   log: roll gain scaling
set rsAlphaFrac to 0.45.    // [-] use this fraction of the measured authority for braking (margin)
set rsAlphaMin  to 0.1.    // [deg/s²]
set rsAlphaMaxL to 5.      // [deg/s²]x
set rsPeriod to 0.04.   // [s] raw steering update interval (25 Hz)
set rsSgnP  to 1.
set rsSgnY  to 1.
set rsSgnR  to 1.
set rsQRcs to 0.003.   // [atm] dynamic pressure below which RCS is always on (≈ 0.3 kPa)
set rsActive to false.

function ReRawSteerInit {
    set rsLastT to time:seconds.
    set rsU     to v(0,0,0).
    set rsUS    to v(0,0,0).
    set rsLastF   to facing:forevector.
    set rsLastTop to facing:topvector.
    set rsW       to v(0,0,0).
    set rsI to v(0,0,0).
    set rsQRef to 0.
    set rsAlphaEstR to 0.
    set rsWLast     to v(0,0,0).
    set rsAlphaEst  to 0.
    set rsAlphaEstR to 0.
    set rsAccF to v(0,0,0).
    set rsTgtF  to facing:forevector.
    set rsTgtT  to facing:topvector.
    set rsTgtTm to -10.
    set rsTgtW  to v(0,0,0).
    set rsBfW   to 0.
    if Bellyflop set rsBfW to 1.
    set rsActive to true.
    unlock steering.
}


//-------------  Reentry Guidance ---------------------
// One fixed flight path, planned with a forward point-mass sim (reFSim) of the rest of the flight:
//      HOLD  straight on the aim heading rePsiH (AoA = energy) until the ship is reY1 from the final line,
//      TURN  bank reSimPhi until the heading is on the final line; the turn ends at P1 (reD1Gap before P2),
//      FINAL wings level to P2 (handover to the bellyflop at reVTerm).
// The final line is the tower line, rotated toward the ship by reRelax = (1 - reKHdg) x tower rotation; the bellyflop aligns the rest.
// reRelax only moves when the turn can't be flown (capacity) or the AoA runs out of range authority (energy band), slowly and one way at a time.
// Per HOLD plan: one sim (S -> T -> G) + a second one every reNSlope plans (AoA slope) + a short turn-now sim every reCapEvery plans (capacity).
//      Newton steps: AoA <- range at P2, reY1 <- lateral at the roll-out (slope 1), rePsiH <- roll-out at P1 (aim).
// --- limits / vehicle ---
set rePhiMaxP   to 28.      // [deg]  max bank in HOLD (path shaping only, no energy banks)
set reYawMaxB   to 75.      // [deg]  max yaw (bank) command
set rePhiMaxH   to 75.      // [deg]  max effective bank in TURN
set reAoARetMax to 66*Scale^0.1.      // [deg]  max AoA at full bank (also the highest TURN AoA)
set reAoAMinP   to 50.      // [deg]  lowest AoA on the path
set reAoAMaxP   to 80.      // [deg]  highest AoA on the path (wings level)
set reAoARate   to 4.       // [deg/s] AoA command rate limit
set reBankRate  to 5.       // [deg/s] bank (yaw) command rate limit
set reTauAtt    to 4.       // [s]    attitude lag (kPhi learning)
set reTauKPhi   to 15.      // [s]    kPhi learning time constant
set reKPhiRate  to 2.       // [deg/s] learn kPhi only while the yaw command changes slower than this
set reKPhiMin   to 0.5.
set reKPhiMax   to 1.2.
set reKEq       to 1.0.     // [-]    HOLD/FINAL: keep enough vertical lift for equilibrium glide
set rePhiEqMin  to 15.      // [deg]  minimum lateral authority even when lift is short
// --- geometry ---
set reD1Gap     to 2000.    // [m]    P1 = P2 + this: the TURN ends on the final line here
set reD2        to 8500.    // [m]    P2: handover to the bellyflop (V = reVTerm) at least this far before the target
set reBfRatio   to 0.58.     // [-]    ... and at least this x the predicted handover altitude 
set reHEndGuess to 17000.   // [m]    handover altitude used for P2 until the plan sim first reaches reVTerm
set reHEndGuessR to 23000.  // [m]    ... same on RSS
set reKHdg      to 0.8.    // [-]    share of the tower rotation flown aerodynamically (the bellyflop aligns the rest)
set reLngPerDeg to 4.      // [m/deg] P2 moves this much closer to the target per degree left to the bellyflop
set reHdgOverMax to 6.      // [deg]  max rotation of the final line past the tower line 13-Scale*8
// --- turn ---
set reAoATurnMin to 52.     // [deg]  lowest AoA in TURN (TURN AoA range = reAoATurnMin .. reAoARetMax, set by the energy)
set reKTrig     to 0.95.    // [-]    turn planned at sin(φ) = k·sin(φ_max)  (rest = reserve for the closed-loop bank)
set reKTurnL    to 1.0.     // [-]    lift factor of the turn in the forward sim (lower = wider turn planned)
set rePhiFbMin  to 5.       // [deg]  lowest TURN bank
set reTurnLag   to 2.       // [s]    the planned turn (from wings level) starts this much after the TURN command (attitude lag)
set reFinHdg    to 2.       // [deg]  TURN ends (FINAL) below this remaining heading change; no TURN for less than this
                            //        ... or earlier by the heading the turn still makes while the bank unwinds: heading rate·(½·|yaw cmd|/reBankRate + reTurnLag)
set reTurnRateTau to 2.     // [s]    filter of the measured heading rate for that roll-out lead
set reTurnRate  to 0.       // [deg/s] measured heading rate toward the final line (filtered)
set rePsiNPrev  to -999.    // [deg]  heading of the last call (heading rate)
set reKLate     to 1.1.     // [-]    safety: still no TURN at reKLate x reVTerm -> FINAL
// --- final line rotation (reRelax) ---
set reKTCap     to 0.9.     // [-]    the planned turn may use this share of what a turn started now could still fly; more -> reRelax up
set reCapEvery  to 4.       // [-]    turn-now capacity sim every n-th HOLD plan
set reRelaxRate to 1.       // [deg/s] max reRelax change from the turn capacity
set reABandLo   to 4.       // [deg]  energy band: HOLD AoA below reAoAMinP + this -> smaller turn (reRelax up) ...
set reABandHi   to 6.       // [deg]  ... above reAoAMaxP - this -> bigger turn (reRelax down, at most to -reHdgOverMax)
set reKRelaxE   to 0.1.     // [deg/s per deg] energy band gain
set reRelaxRateE to 0.5.    // [deg/s] max reRelax change from the energy band
set reKCap      to 0.97.    // [-]    converged plan, aim saturated, roll-out below k·reVTerm and past P2: turn too big -> reRelax up
set reKCapT     to 0.9.     // [-]    TURN at full bank and roll-out below k·reVTerm: reRelax up
set reTermYMax  to 2000.    // [m]    reRelax never leaves the bellyflop more than this cross-track offset at P2: reRelax ≤ asin(reTermYMax/P2).
set reNConv     to 3.       // [-]    plans in a row within reYTol / reXTolC before the converged-plan rule may act
set reYTol      to 2000.    // [m]    lateral tolerance of a converged plan (or 2% of the lateral distance)
set reXTolC     to 3000.    // [m]    range tolerance of a converged plan (or 2% of the distance)
// --- HOLD ---
set reHoldTh    to 32.      // [s]    HOLD heading time constant toward rePsiH (larger = calmer bank); the sim flies the same law
set reAStep     to 5.       // [deg]  max AoA step per plan
set rePsiStep   to 4.       // [deg]  max aim-heading step per plan
set rePsiWin    to 15.      // [deg]  aim heading at most this far from the current heading (the HOLD bank can't fly more: anti-windup)
set reLagMin    to 0.3.     // [-]    aim heading frozen when the straight leg is too short for the HOLD law to fly a change (the turn start does the rest)
set reY1Init    to 0.3.     // [-]    first guess of the turn start: this share of the lateral distance (early side: the turn completes)
set reNSlope    to 4.       // [-]    AoA slope (range per degree) refreshed every n-th plan (second sim)
set reTrigLead  to 6.       // [s]    no new HOLD plan when the turn start is closer than this (the trigger is then checked every call)
set reQStart    to 0.002.
// --- forward sim ---
set reSimDtMax  to 8.       // [s]    max step
set reSimDE     to 0.06.    // [-]    max speed loss per step
set reSimDPsi   to 3.       // [deg]  max heading change per step (turn)
set reSimNMax   to 50.      // [-]    max steps per sim
set reSimStretch to 0.4.    // [-]    after this share of reSimNMax the steps get coarser (up to 4×), so the sim still reaches its end
set reSimVK     to 0.9.     // [-]    S/G phases stop below this x reVTerm
set reSimVKT    to 0.5.     // [-]    a turn may run down to this x reVTerm (its roll-out speed shows an energy shortfall)
set reRAOffW    to 6.       // [Mach] the measured axial/normal offset is used in full at the current Mach, fading to 0 this far away
set reTauAero   to 5.       // [s]    filter of the axial/normal force ratio
// --- after the turn (FINAL) ---
set reFinPhi    to 80.      // [deg]  max bank in FINAL
set reFinTv     to 10.      // [s]    FINAL lateral-speed loop time constant (≥ ~1.5× the bank response lag)
set reFinTp     to 20.      // [s]    FINAL position loop time constant (≈ 2·reFinTv for ζ ≈ 0.7)
set reFinLead   to 6.       // [s]    FINAL: lateral speed predicted this far ahead from the measured lateral accel (bank lag)
set reSpPeriod  to 3.       // [s]    HOLD plan interval (and FINAL while V > reKPerV x reVTerm)
set reSpPeriodT to 1.       // [s]    TURN / late FINAL plan interval
set reKPerV     to 3.       // [-]    FINAL plans every reSpPeriodT below this x reVTerm
// --- windows / terminal ---
set reLMin      to 0.3.     // [m/s²] min lift to run (true lift now; the old 1.0 included the ~0.65 m/s² rotating-frame artifact)
set reWarpMaxG  to 3.       // [-]    max physics-warp index while the path guidance runs (1 = 2x, 2 = 3x, 3 = 4x). -1 = no cap
set reRAMinN    to 1.5.     // [m/s²] learn the axial/normal ratio only above this normal accel
set reVEnd      to 330.
set reAltEnd    to 750.
set reAccTau    to 1.0.     // [s]    aero accel filter
set reVTerm     to 330.     // [m/s]  below: terminal (bellyflop) mode
set reDobMarginDeg to 3.    // [deg]  deorbit aims this far past the target
set reTermLookMin to 300.  // [m]    bellyflop lateral: line following, look-ahead distance at least this
set reTermLookT  to 15.    // [s]    ... and horizontal speed x this. Wanted track = final line + atan(-cross-track/look-ahead)
set reTermLookK  to 0.5.  // [-]    ... but at most this x the distance to the aim point (gain rises toward the target)
set reTermLookNear to 50. // [m]    ... and never below this (near the end)
set reTermTrkT   to 8.     // [s]    bellyflop lateral: track error is removed with this time constant (lateral accel = v_h·track error/T)
set reTermYawMax to 50.    // [deg]  bellyflop lateral: max lift bank (yaw) for lateral accel; cos(50°) = 64 % of the lift stays in the glide
set reTermLiftTau to 2.    // [s]    bellyflop lateral: filter of the measured lift the yaw is computed from
set reTermLiftF  to 0.     // [m/s²] filtered lift
set reTermTrkErr to 0.     // [deg]  log: track error (+ = turn toward the command side)
set reAoAMinT   to 74.
set reAoAMaxT   to 87.
set reTermKR    to 7.5.    // [-]    bellyflop L/D = C·cot(AoA)^reTermKN: start value of the measured C
set reTermKN    to 2.4.    // [-]    exponent: L/D falls much faster with AoA than cot(AoA) (Dec-13 Stock fit, 349 points: L/D 0.34 at 74°, 0.10 at 80°; n = 1 left 2x the scatter)
set reTermKTau  to 0.65.    // [-]    the excess horizontal speed decays with tau = k·V/drag
set reTermHGate to 3600.   // [m]    bellyflop gate: the upper bellyflop aims to be on the final descent here; below it the landing AoA (stable descent) with small corrections
set reTermHBlend to 1000.  // [m]    the upper law hands over to the gate law over this height above the gate
set reTermDA    to 3.      // [deg]  below the gate: AoA = LandingAoA ± this
set reTermHMin  to 500.    // [m]    below the gate: correction gain floor (height the remaining error is spread over)
set reTermKREst to 0.      // [-]    bellyflop glide factor C measured in flight, starts at reTermKR
set reTermKRTau to 8.      // [s]    filter time of the measured glide factor C = total lift/drag·tan(AoA)^reTermKN, clamped to 0.6-1.6 x reTermKR
set reTermAoATau to 2.5.   // [s]    bellyflop: AoA command approaches its target with this time constant (and at most reAoARateT)
set reFinLMin   to 2.       // [m/s²] FINAL: bank command fades out below this lift 
set reAoARateT  to 2.       // [deg/s] AoA rate in the bellyflop
set reRollMaxT  to 5.       // [deg] max belly roll in the bellyflop
set reYawRollK0 to 1.4.     // [-]   coordination yaw per degree of roll
set reKYawA     to 0.2.     // [-]   lateral accel per sin(yaw), in g  (≈ L/D in the bellyflop, ~0.1-0.2 at 74-87° AoA; smaller = more yaw per demand)
set reYawMaxT   to 80.      // [deg] max yaw in the bellyflop
set reFrameBlend to 8.
set reRollRate  to 1.5.       // [deg/s] roll command rate
set reSteerTau  to 1.0.     // [s]  target filter
set reSteerLead to 0.5.     // [s]  bellyflop: build the target on the velocity predicted this far ahead (cancels the filter lag of the turning path)
set reTerm      to false.
set reAoACmd    to 0.
set reGActive   to false.
set reYawCmd    to 0.
set reRangeErr  to 0.
set reYawLagF   to 0.
set reYawCmdLast to 0.
set reLLETime   to 0.
set reMode      to "-".

// logging
set reLogOn     to true.    // [-]    write the guidance state to 0:/ReGuidLog.csv (needs a KSC connection, like the other logs)
set reLogPeriod to 2.       // [s]    log interval (path)
set reLogPeriodT to 0.4.    // [s]    log interval (bellyflop), every guidance step
set reLogFile   to "0:/ReGuidLog.csv".
set reLogClear  to true.     // [-]    start a new log file at every program run (false: append)


function reWrap360 { parameter a. return a - 360*floor(a/360). }

function reLogOk { return reLogOn and homeconnection:isconnected. }

function reLogHead {                                // once per program run: settings line + column names
    if not (defined reLogT0) {
        set reLogT0 to time:seconds.
        if reLogClear and exists(reLogFile) deletepath(reLogFile).
        set reLogLast to 0.
        LOG ("# ReGuid v11 log " + timestamp():calendar + " " + timestamp():clock + " | body " + body:name + " | Scale " + Scale + " | mass " + round(ship:mass,1) + " t | RSS tables " + RSS + " | kHdg " + reKHdg + " | D1Gap " + reD1Gap + " | D2 " + reD2 + " | BfRatio " + reBfRatio + " | LngPerDeg " + reLngPerDeg + " | HdgOverMax " + reHdgOverMax + " | AoAMinP " + reAoAMinP + " | AoAMaxP " + reAoAMaxP + " | AoATurnMin " + reAoATurnMin + " | AoARetMax " + reAoARetMax + " | PhiMaxP " + rePhiMaxP + " | PhiMaxH " + rePhiMaxH + " | KTrig " + reKTrig + " | KTurnL " + reKTurnL + " | HoldTh " + reHoldTh + " | KTCap " + reKTCap + " | CapEvery " + reCapEvery + " | RelaxRate " + reRelaxRate + " | ABandLo " + reABandLo + " | ABandHi " + reABandHi + " | KRelaxE " + reKRelaxE + " | KCap " + reKCap + " | KCapT " + reKCapT + " | PsiWin " + rePsiWin + " | LagMin " + reLagMin + " | Y1Init " + reY1Init + " | NSlope " + reNSlope + " | SimNMax " + reSimNMax + " | SimDtMax " + reSimDtMax + " | SimVKT " + reSimVKT + " | RAOffW " + reRAOffW + " | SpPeriod " + reSpPeriod + " | SpPeriodT " + reSpPeriodT + " | VTerm " + reVTerm + " | LMin " + reLMin + " | WarpMaxG " + reWarpMaxG + " | TermKR " + reTermKR + " | TermKN " + reTermKN + " | TermKTau " + reTermKTau + " | FinLMin " + reFinLMin + " | TermHGate " + reTermHGate + " | TermHBlend " + reTermHBlend + " | TermDA " + reTermDA + " | TermKRTau " + reTermKRTau + " | TermAoATau " + reTermAoATau + " | TermLookMin " + reTermLookMin + " | TermLookT " + reTermLookT + " | TermLookK/Near " + reTermLookK + "/" + reTermLookNear + " | TermTrkT " + reTermTrkT + " | TermYawMax " + reTermYawMax + " | TermYMax " + reTermYMax + " | HEndGuess " + reHEndGuess + "/" + reHEndGuessR + " | TurnRateTau " + reTurnRateTau + " | KqMin " + rsKqMin + " | AlphaTuneR " + rsAlphaTuneR + " | KqMinR " + rsKqMinR + " | ipu " + config:ipu + " | warp " + kuniverse:timewarp:rate) to reLogFile.
        LOG "t,mode,V,alt,vs,gam,dist,x,y,psi,aoaCmd,aoa,yaw,phiMeas,kPhi,lift,q_kPa,cn,eps,psiH,y1,nConv,capShort,yEnd,vS,psiS,xR,vR,rangeErr,slA,dPsiMax,relax,aH,aT,phFB,aF,simN,lngErr,latErr,lat,lng,dtUpd,mach,rA,rAOff,Nn,warp,hEnd,xH,kT,nPlan,rot,rsAlpha,rsKq,rsBfW,uPitch,wPitch,rsAlphaR,rsKqR,uRoll,wRoll,uYaw,rollCmd" to reLogFile.
    }
}

function reLogEv {                                  // event line (also to the normal log)
    parameter logMessage.
    LogToFile(logMessage).
    if reLogOk() {
        reLogHead().
        LOG ("# " + round(time:seconds - reLogT0, 1) + " " + logMessage) to reLogFile.
    }
}

function reLogRow {                                 // one state row every reLogPeriod
    parameter logTag, logX, logY, logPsi, logGamma, logLift, logPhi, logAoA.
    if not reLogOk() return.
    reLogHead().
    local logPeriod is reLogPeriod.
    if logTag = "TERM" set logPeriod to reLogPeriodT.
    if time:seconds < reLogLast + logPeriod return.
    set reLogLast to time:seconds.
    local logLngErr is 0.  local logLatErr is 0.
    local logSteer is "0,0,0,0,0,0,0,0,0,0,0".          // raw steering controller: authority estimate, gain scaling, bellyflop gain share, pitch input, pitch rate, the same for roll, yaw input, belly roll command
    if (defined rsAlphaEst) and rsActive set logSteer to round(rsAlphaEst, 2) + "," + round(rsKqLog, 2) + "," + round(rsBfW, 2) + "," + round(rsU:x, 3) + "," + round(rsW:x, 2)
        + "," + round(rsAlphaEstR, 2) + "," + round(rsKqRLog, 2) + "," + round(rsU:z, 3) + "," + round(rsW:z, 2) + "," + round(rsU:y, 3) + "," + round(reRollCmd, 2).
    if (defined LngLatErrorList) and LngLatErrorList:typename = "List" and LngLatErrorList:length > 1 { set logLngErr to LngLatErrorList[0]. set logLatErr to LngLatErrorList[1]. }
    LOG (round(time:seconds - reLogT0, 1) + "," + logTag + "," + round(airspeed, 1) + "," + round(altitude) + "," + round(verticalspeed, 1) + "," + round(logGamma, 2) + "," + round(reArc(ship:position, TgtLandingzone:position)) + "," + round(logX) + "," + round(logY) + "," + round(logPsi, 2)
        + "," + round(reAoACmd, 1) + "," + round(logAoA, 1) + "," + round(reYawCmd, 1) + "," + round(logPhi, 1) + "," + round(reKPhi, 3) + "," + round(logLift, 2) + "," + round(ship:q*101.325, 3) + "," + reEqCN + "," + round(reEps, 4)
        + "," + round(rePsiH, 2) + "," + round(reY1) + "," + reNConvN + "," + reCapShort + "," + round(reYEnd) + "," + round(reVS) + "," + round(rePsiS, 1) + "," + round(reXR) + "," + round(reVR)
        + "," + round(reRangeErr) + "," + round(reSlA) + "," + round(reDPsiMax, 1) + "," + round(reRelax, 2) + "," + round(reAH, 1) + "," + round(reAT, 1) + "," + round(rePhFB, 1) + "," + round(reAF, 1) + "," + reSimNP
        + "," + round(logLngErr) + "," + round(logLatErr) + "," + round(ship:geoposition:lat, 5) + "," + round(ship:geoposition:lng, 5)
        + "," + round(reDtG, 2) + "," + round(reMach, 2) + "," + round(reRA, 3) + "," + round(reRAOff, 3) + "," + reEqNn + "," + kuniverse:timewarp:rate + "," + round(reHEnd) + "," + round(reXH) + "," + round(reKT, 3) + "," + reNPlan + "," + round(reRot, 1) + "," + logSteer) to reLogFile.
}

function reArc {                                    // great-circle distance [m]
    parameter arcPosA, arcPosB.
    return body:radius * vang(arcPosA - body:position, arcPosB - body:position) * constant:pi/180.
}

function ReGuidInit {
    set reLastT    to time:seconds.
    set reFinal    to false.
    set reE1Term   to v(0,0,0).
    set reE1Path   to v(0,0,0).
    set reLastVelO to velocity:orbit.
    set reSunPrev  to (sun:position - body:position):normalized.
    set reGasK     to 1.4*8.3145/0.029.
    if body:atm:exists set reGasK to body:atm:adiabaticindex*8.3145/max(0.001, body:atm:molarmass).   // [J/(kg K)] gamma·R/M for the speed of sound
    set reEqNn     to 0.  set reRA to -9.  set reRAOff to 0.  set reMach to 0.  set reDtG to 0.  set reHEnd to 0.
    set reRAKAoA   to 0.
    if RSS set reRAKAoA to 0.025.                                         // [1/deg] axial/normal ratio grows 2.5% per degree below AoA 65 (RSS log fit)
    set reAeroV    to v(0,0,0).
    if not (defined reApprHdg) set reApprHdg to 0.
    set reRollCmd  to 0.
    set reFrameT0  to -1.
    set reKPhi     to 1.
    set reDbgPhiM  to 0.
    set reEps      to 0.
    set reSpLast   to 0.
    set reSigP to 1.  set reSigR to 1.
    set reTurnOn to false.  set reTrig to "".
    set reSimPhi to 45.  set reEqPhi to 60.  set reSimSinH to sin(rePhiMaxP).  set reDragNow to 1.
    set reEqRot to 0.  set reEqCN to 1.
    set reRelax to 0.  set reRot to -1.
    set rePsiH to -999.  set reY1 to 0.  set reKT to 0.35.  set reSlA to 0.  set reNConvN to 0.  set reCapShort to false.  set reDPsiMax to 0.
    set reYEnd to 0.  set reVS to 0.  set rePsiS to 0.  set reXR to 0.  set reVR to 0.
    set reAH to -1.  set reAT to -1.  set reAF to -1.  set rePhFB to 45.
    set reXH to 0.  set reNPlan to 0.  set reSimN to 0.  set reSimNP to 0.  set reSimXVT to 1e12.
    set reTermX to 0.  set reTermY to 0.  set reTermRNeed to 0.
    set reRangeErr to 0.
    set reTermX to 0.  set reTermY to 0.  set reTermRNeed to 0.  set reTermKREst to 0.  set reTermLiftF to 0.  set reTermTrkErr to 0.
    set reTurnLog to list(0, 0, 0).  set reRollLog to list(0, 0, 0).
    set reTurnRate to 0.  set rePsiNPrev to -999.
    set reInit to true.
}

function reFTab {          // normal force vs Mach, relative to the hypersonic value (Stock: fit to the v10e log, RSS: fit to the two RSS logs; same numbers inline in reFSim)
    parameter tabMach.
    if RSS {
        if tabMach >= 10 return 1.
        if tabMach >= 8 return 1.036 - 0.018*(tabMach - 8).
        if tabMach >= 6 return 0.893 + 0.0715*(tabMach - 6).
        if tabMach >= 4 return 0.893.
        if tabMach >= 3 return 1.036 - 0.143*(tabMach - 3).
        if tabMach >= 2 return 1.286 - 0.25*(tabMach - 2).
        if tabMach >= 1.5 return 1.5 - 0.428*(tabMach - 1.5).
        if tabMach >= 1 return 1.643 - 0.286*(tabMach - 1).
        return 1.643.
    }
    if tabMach >= 4 return 1.
    if tabMach >= 3.2 return 1.05 - 0.0625*(tabMach - 3.2).
    if tabMach >= 2.5 return 1.4 - 0.5*(tabMach - 2.5).
    if tabMach >= 2 return 1.68 - 0.56*(tabMach - 2).
    if tabMach >= 1.5 return 1.8 - 0.24*(tabMach - 1.5).
    if tabMach >= 1.2 return 1.9 - 0.333*(tabMach - 1.2).
    return 1.9.
}

function reRTab {          // axial/normal force ratio vs Mach at AoA 65 (Stock: v10e log, RSS: RSS logs; same numbers inline in reFSim) and AoA tabAoA
    parameter tabMach, tabAoA.
    local tabRatio is 0.
    if RSS {
        if tabMach >= 22 set tabRatio to 0.21.
        else if tabMach >= 20 set tabRatio to 0.20 + 0.005*(tabMach - 20).
        else if tabMach >= 16 set tabRatio to 0.18 + 0.005*(tabMach - 16).
        else if tabMach >= 12 set tabRatio to 0.155 + 0.00625*(tabMach - 12).
        else if tabMach >= 8 set tabRatio to 0.095 + 0.015*(tabMach - 8).
        else if tabMach >= 6 set tabRatio to 0.066 + 0.0145*(tabMach - 6).
        else if tabMach >= 4 set tabRatio to 0.03 + 0.018*(tabMach - 4).
        else if tabMach >= 3 set tabRatio to 0.03*(tabMach - 3).
        else if tabMach >= 2 set tabRatio to 0.
        else if tabMach >= 1.5 set tabRatio to -0.03 + 0.06*(tabMach - 1.5).
        else set tabRatio to -0.03.
    }
    else {
        if tabMach >= 5 set tabRatio to 0.03.
        else if tabMach >= 4 set tabRatio to 0.065 - 0.035*(tabMach - 4).
        else if tabMach >= 3.25 set tabRatio to 0.045 + 0.02667*(tabMach - 3.25).
        else if tabMach >= 2.67 set tabRatio to 0.0776*(tabMach - 2.67).
        else if tabMach >= 2 set tabRatio to -0.035 + 0.0522*(tabMach - 2).
        else if tabMach >= 1.63 set tabRatio to -0.012 - 0.0622*(tabMach - 1.63).
        else if tabMach >= 1.29 set tabRatio to 0.045 - 0.1676*(tabMach - 1.29).
        else set tabRatio to 0.1 - 0.1897*(max(1, tabMach) - 1).
    }
    if tabRatio > 0 set tabRatio to tabRatio*(1 + reRAKAoA*(65 - tabAoA)).
    return tabRatio.
}

function reFSim {          // forward point-mass sim in the plan frame: final line = +x through the target, the ship's side = +y, psi = heading vs the line
    parameter simX, simY, simPsi, simVel, simAlt, simGam, simBank, simPhases.   // [m] [m] [deg] [m/s] [m] [deg flight path angle] [deg effective bank, + turns toward +psi] [phase list]
    // phase = list(kind, AoA, bank or heading, end):
    //   "S"  straight: the HOLD law flies the heading toward the given heading (time constant reHoldTh, bank sin = reSimSinH); ends at y <= end
    //   "T"  turn at the given bank toward heading = end; may run down to reSimVKT x reVTerm
    //   "G"  wings level glide; ends at V <= end (the last step is interpolated back to it)
    // returns one list per phase: (x, y, psi, V, alt, gamma, path, completed, bank, ds/dlnV at the end) and reSimXVT = x where V passed reVTerm (1e12 = not reached)
    local simOut is list().
    local simPath is 0.
    local simSteps is 0.
    local simBankRate is max(0.5, reBankRate*reKPhi).                     // [deg/s] effective bank rate
    local simStretchAt is reSimStretch*reSimNMax.
    local simPrevX is simX.  local simPrevY is simY.  local simPrevAlt is simAlt.  local simPrevPath is 0.  local simPrevVel is simVel.
    local simSpeedLoss is reDragNow.                                       // [m/s²] dV/dt of the last step (for ds/dlnV)
    local simOffset is reRAOff.  local simMachNow is reMach.  local simOffW is reRAOffW.
    set reSimXVT to 1e12.
    for simPhase in simPhases {
        local simKind is simPhase[0].
        local simSinA is sin(simPhase[1]).
        local simCosA is cos(simPhase[1]).
        local simKAoA is 1 + reRAKAoA*(65 - simPhase[1]).
        local simEnd is simPhase[3].
        local simTurnSign is 1.
        local simBankTgt is 0.
        if simKind = "T" { if simPsi > simEnd set simTurnSign to -1. set simBankTgt to simTurnSign*simPhase[2]. }
        local simFloor is reSimVK*reVTerm.
        if simKind = "T" set simFloor to reSimVKT*reVTerm.
        local simDone is false.
        local simLagLeft is 0.                                             // a turn from wings level starts after the attitude lag
        if simKind = "T" and abs(simBank) < 1 set simLagLeft to reTurnLag.
        until simSteps >= reSimNMax or simAlt < 0 or simVel < simFloor {
            if simKind = "S" { if simY <= simEnd { set simDone to true. break. } }
            else if simKind = "T" { if simTurnSign*(simPsi - simEnd) >= 0 { set simDone to true. break. } }
            else if simVel <= simEnd { set simDone to true. break. }
            local simTemp is max(1, body:atm:altitudetemperature(simAlt)).
            local simMach is simVel/sqrt(reGasK*simTemp).
            local simNorm is reEqNn*body:atm:altitudepressure(simAlt)/simTemp*simVel^2.   // [m/s²] normal force, before the Mach factor
            local simRatio is 0.                                           // axial/normal force ratio
            if RSS {
                if simMach < 10 {
                    if simMach >= 8 set simNorm to simNorm*(1.036 - 0.018*(simMach - 8)).
                    else if simMach >= 6 set simNorm to simNorm*(0.893 + 0.0715*(simMach - 6)).
                    else if simMach >= 4 set simNorm to simNorm*0.893.
                    else if simMach >= 3 set simNorm to simNorm*(1.036 - 0.143*(simMach - 3)).
                    else if simMach >= 2 set simNorm to simNorm*(1.286 - 0.25*(simMach - 2)).
                    else if simMach >= 1.5 set simNorm to simNorm*(1.5 - 0.428*(simMach - 1.5)).
                    else if simMach >= 1 set simNorm to simNorm*(1.643 - 0.286*(simMach - 1)).
                    else set simNorm to simNorm*1.643.
                }
                if simMach >= 22 set simRatio to 0.21.
                else if simMach >= 16 set simRatio to 0.18 + 0.005*(simMach - 16).
                else if simMach >= 12 set simRatio to 0.155 + 0.00625*(simMach - 12).
                else if simMach >= 8 set simRatio to 0.095 + 0.015*(simMach - 8).
                else if simMach >= 6 set simRatio to 0.066 + 0.0145*(simMach - 6).
                else if simMach >= 4 set simRatio to 0.03 + 0.018*(simMach - 4).
                else if simMach >= 3 set simRatio to 0.03*(simMach - 3).
                else if simMach < 2 set simRatio to max(-0.03, -0.03 + 0.06*(simMach - 1.5)).
            }
            else {
                if simMach < 4 {
                    if simMach >= 3.2 set simNorm to simNorm*(1.05 - 0.0625*(simMach - 3.2)).
                    else if simMach >= 2.5 set simNorm to simNorm*(1.4 - 0.5*(simMach - 2.5)).
                    else if simMach >= 2 set simNorm to simNorm*(1.68 - 0.56*(simMach - 2)).
                    else if simMach >= 1.5 set simNorm to simNorm*(1.8 - 0.24*(simMach - 1.5)).
                    else if simMach >= 1.2 set simNorm to simNorm*(1.9 - 0.333*(simMach - 1.2)).
                    else set simNorm to simNorm*1.9.
                }
                if simMach >= 5 set simRatio to 0.03.
                else if simMach >= 4 set simRatio to 0.065 - 0.035*(simMach - 4).
                else if simMach >= 3.25 set simRatio to 0.045 + 0.02667*(simMach - 3.25).
                else if simMach >= 2.67 set simRatio to 0.0776*(simMach - 2.67).
                else if simMach >= 2 set simRatio to -0.035 + 0.0522*(simMach - 2).
                else if simMach >= 1.63 set simRatio to -0.012 - 0.0622*(simMach - 1.63).
                else if simMach >= 1.29 set simRatio to 0.045 - 0.1676*(simMach - 1.29).
                else set simRatio to 0.1 - 0.1897*(max(1, simMach) - 1).
            }
            if simRatio > 0 set simRatio to simRatio*simKAoA.
            set simRatio to simRatio + simOffset*max(0, 1 - abs(simMach - simMachNow)/simOffW).   // measured offset, fading away from the current Mach
            local simLift is max(0.01*simNorm, simNorm*(simCosA - simRatio*simSinA)).
            local simDrag is max(1e-4, simNorm*(simSinA + simRatio*simCosA)).
            if simKind = "T" set simLift to simLift*reKTurnL.
            local simDt is max(0.5, min(reSimDtMax, reSimDE*simVel/simDrag)).
            local simStretch is 1.                                         // step stretch when the step budget runs low
            if simSteps > simStretchAt set simStretch to 1 + 3*(simSteps - simStretchAt)/max(1, reSimNMax - simStretchAt).
            set simDt to simDt*simStretch.
            if simKind = "S" { if simPsi < 0 set simDt to max(0.2, min(simDt, (simY - simEnd)/max(1, -simVel*sin(simPsi)) + 0.2)). }   // end on the turn-start line
            else if simKind = "T" {
                if abs(simBank - simBankTgt) > 0.5 set simDt to min(simDt, simStretch).
                local simStepPsi is 57.2958*simLift*abs(sin(simBank))/max(1, simVel)*simDt.
                if simStepPsi > reSimDPsi*simStretch set simDt to simDt*reSimDPsi*simStretch/simStepPsi.
                set simDt to max(0.2, simDt).
            }
            local simBankGoal is simBankTgt.
            if simLagLeft > 0 { set simBankGoal to 0. set simDt to max(0.2, min(simDt, simLagLeft)). set simLagLeft to simLagLeft - simDt. }
            set simPrevX to simX.  set simPrevY to simY.  set simPrevAlt to simAlt.  set simPrevPath to simPath.  set simPrevVel to simVel.
            local simTurnRate is 0.                                        // [deg/s]
            if simKind = "S" {
                set simBank to 0.
                local simRateMax is 57.2958*simLift*reSimSinH/max(1, simVel).
                set simTurnRate to max(-simRateMax, min(simRateMax, (simPhase[2] - simPsi)/max(simDt, reHoldTh))).
            }
            else {
                set simBank to simBank + max(-simBankRate*simDt, min(simBankRate*simDt, simBankGoal - simBank)).
                set simTurnRate to 57.2958*simLift*sin(simBank)/max(1, simVel).
            }
            local simDs is simVel*cos(simGam)*simDt.
            local simPsiMid is simPsi + 0.5*simTurnRate*simDt.
            set simX to simX + simDs*cos(simPsiMid).
            set simY to simY + simDs*sin(simPsiMid).
            set simPath to simPath + simDs.
            set simPsi to simPsi + simTurnRate*simDt.
            if simKind = "T" and simTurnSign*(simPsi - simEnd) > 0 set simPsi to simEnd.
            local simRad is body:radius + simAlt.
            local simGrav is body:mu/simRad^2.
            set simSpeedLoss to simDrag + simGrav*sin(simGam).
            set simVel to simVel - simSpeedLoss*simDt.
            set simGam to simGam + 57.2958*(simLift*cos(simBank) - (simGrav - (simVel + reEqRot)^2/simRad)*cos(simGam))/max(1, simVel)*simDt.
            set simAlt to simAlt + simVel*sin(simGam)*simDt.
            set simSteps to simSteps + 1.
            if reSimXVT > 1e11 and simVel <= reVTerm and simPrevVel > reVTerm set reSimXVT to simPrevX + (simPrevVel - reVTerm)/max(1e-6, simPrevVel - simVel)*(simX - simPrevX).
        }
        if simKind = "G" and simDone and simSteps > 0 and simVel < simEnd and simPrevVel > simVel {   // back to the step where V = end
            local simBack is (simEnd - simVel)/(simPrevVel - simVel).
            set simX to simX - simBack*(simX - simPrevX).
            set simY to simY - simBack*(simY - simPrevY).
            set simAlt to simAlt - simBack*(simAlt - simPrevAlt).
            set simPath to simPath - simBack*(simPath - simPrevPath).
            set simVel to simEnd.
        }
        simOut:add(list(simX, simY, simPsi, simVel, simAlt, simGam, simPath, simDone, simBank, simVel^2*cos(simGam)/max(0.1, simSpeedLoss))).
    }
    set reSimN to reSimN + simSteps.
    return simOut.
}

function reXEnd {          // end x of a G phase, extrapolated to V = reVTerm along ds/dlnV if the sim stopped above/below it
    parameter endState.
    return endState[0] + endState[9]*ln(max(1, endState[3])/reVTerm).
}

function reXEndPlan {      // handover x of a plan: inside the turn if the turn ends below reVTerm, else the end of the glide
    parameter planOut, turnIndex.
    if reSimXVT < 1e11 and planOut[turnIndex][3] < reVTerm return reSimXVT.
    return reXEnd(planOut[planOut:length - 1]).
}



function slActuateCoM {  // actuate out just so far that the engine's thrust passes through the CoM: no torque while only some engines burn
    // (as the single-engine insertion / deorbit burns). Dec-25 RSS v36: full actuate out on the lit engine -> no flip rotation for the first 0.3 s;
    // before actuate out existed the 1-2 lit engines of the stagger pushed off-axis.
    parameter actEng.
    if not actEng:hassuffix("activate") return.
    if not actEng:hasmodule("ModuleSEPRaptor") return.
    local actMod is actEng:getmodule("ModuleSEPRaptor").
    local actAngle is vang(ship:position - actEng:position, facing:forevector).          // [deg] engine -> CoM vs the ship axis (ship:position = CoM)
    local actTravel is slActuateTravel(actMod).                                      // [deg]
    local actLim is min(100, max(0, 100*actAngle/actTravel)).                         // [%]
    if actMod:hasfield("actuate limit") actMod:setfield("actuate limit", actLim).
    if actMod:hasaction("enable actuate out") actMod:doaction("enable actuate out", true).
    set slActuateTxt to slActuateTxt + round(actAngle, 1) + "° (" + round(actLim) + "% of " + round(actTravel, 1) + "°) ".
}

function slActuateTravel {  // [deg] full actuate-out travel: hidden field gimbalOutRange (kOS 1.6+: GETHIDDENFIELD), else slActuateMax
    // The field is looked up by name with spaces removed and case ignored, so "gimbalOutRange" and a GUI name like "Gimbal Out Range" both match.
    parameter travMod.
    if not travMod:hassuffix("allhiddenfieldnames") return slActuateMax.
    for travName in travMod:allhiddenfieldnames {
        if travName:replace(" ", ""):tolower = "gimbaloutrange" {
            local travVal is travMod:gethiddenfield(travName).
            if travVal:istype("String") set travVal to travVal:tonumber(-1).
            if travVal:istype("Scalar") { if travVal > 0 return travVal. }
        }
    }
    return slActuateMax.
}

function slActuateOff {  // back to centre, actuate limit back to 100 (as after the insertion / deorbit burns)
    parameter actEng.
    if not actEng:hassuffix("activate") return.
    if not actEng:hasmodule("ModuleSEPRaptor") return.
    local actMod is actEng:getmodule("ModuleSEPRaptor").
    if actMod:hasaction("disable actuate out") actMod:doaction("disable actuate out", true).
    if actMod:hasfield("actuate limit") actMod:setfield("actuate limit", 100).
}

function slFlipGimbScale {  // [-] flip pitch input scale so the authority at full input is the tuned one (slFlipGimbRef gimbal)
    // authority model of the flip (as flipAlphaU): flaps slFlipAeroA, gimbal (1 - slFlipAeroA)·thr/slFlipThrRef. The flaps follow the gimbal
    // fraction (Fpitch = gimbal:pitchangle·FlapAuthority), so the input scale k acts on both: k·(gimb·r + flaps) = gimb + flaps, r = gimbal/ref.
    parameter gimbThr.
    if slFlipGimbRef <= 0 or slGimbMax <= slFlipGimbRef return 1.
    local gimbR is slGimbMax/slFlipGimbRef.                                                              // [-]
    local gimbShare is max(0, min(1, slFlipAeroA + (1 - slFlipAeroA)*gimbThr/slFlipThrRef) - slFlipAeroA).   // [-] gimbal part of the tuned authority
    return min(1, (gimbShare + slFlipAeroA)/max(0.01, gimbShare*gimbR + slFlipAeroA)).
}


// ---------- CG tuning ----------
set slThrMargin to 0.05.     // [-]    upper replan band
set slFlipThr   to 0.6.     // [-]    throttle during the flip (fixed, only with slFlipThrAuto false; start value otherwise)
set slFlipThrAuto to true.   // [-]    flip throttle from the plan below instead of the fixed slFlipThr
set slFlipThrMin to 0.45.    // [-]    authority floor (pitch accel needs thrust)
set slFlipTWRMax to 2.0.    // [-]    flip thrust-to-weight cap (x g): floor, authority and comfort braking stay below it; only braking needed to stop in time goes above
set slFlipBurnMarg to 0.1.  // [-]    no over-braking: the flip leaves at least the sink speed the burn can stop at ThrottleMin + this
set slFlipThrRef to 0.6.     // [-]    throttle slFlipAlpha was tuned at
set slFlipAeroA  to 0.3.     // [-]    share of slFlipAlpha that comes from the flaps, not the gimbal
set slFlipTCorr  to 8*Scale^0.4.       // [s]    wanted burn time after the flip (to correct the position) ...
set slFlipTCMin  to 6*Scale^0.4.       // [s]    ... at least this, even if it pushes past slFlipXLong
set slFlipXLong  to ShipHeight*1.24. // [m]   allowed drift past the tower after the flip (x + vx*slFlipTH)
set slFlipTH     to 2.4*Scale^0.5.       // [s]    drift look-ahead after the flip (the burn needs about this to stop the push)
set slFlipKN     to 0.9.     // [-]    cross-flow normal force (share of the measured drag at flip start)
set slFlipPlanDt to 0.25.    // [s]    replan period
set slFlipDts    to 0.3.     // [s]    plan step
set slFlipU      to 0.6.
set slFlipXM     to 0.
set slFlipCap    to 1.
set slFlipNext   to 0.
set slFlipEngF   to 0.
set slFlipHDir   to v(1,0,0).
set slFlipAlpha to 33.       // [deg/s²] usable pitch angular accel (not /Scale: RSS Dec-15 measured flipAR 1.28-1.34 with 33, i.e. ~32°/s² at 0.39 throttle; 33/Scale would sit on slFlipAdHi)
set slFlipWMax  to 45*Scale^0.65.       // [deg/s] max flip rate
set slFlipKw    to 0.12.     // [1/(deg/s)] rate-loop gain
set slFlipKA    to 0.6.      // [-]    share of slFlipAlpha the braking curve plans with (margin for less pitch authority)
set slFlipLead  to 0.3.      // [s]    braking starts this much earlier (gimbal / engine response lag; Dec-14 log: ~0.25 s. 0.8 braked the flip to 5°/s at 20° before the target, near vertical)
set slFlipAdTau to 0.6.      // [s]    flip authority: measured pitch accel per unit pitch input, filter time ...
set slFlipAdLo  to 0.7.      // [-]    ... used as this ...
set slFlipAdHi  to 1.6.      // [-]    ... to this share of the slFlipAlpha model (Dec-14 log: ~27°/s² measured vs 20 planned)
set slFlipPredMax  to 0.7*Scale^0.5.  // [s]    flip target: horizontal law looks ahead by the time the nose still needs (at most this) ... 
set slFlipPredWMin to 15.    // [deg/s] ... = remaining angle / max(closing rate, this)
set slFlipTMax  to 8*Scale^0.4.        // [s]    hand over to SteeringManager after this flip time at the latest
set slFlipSign  to 1.
set slFlipGimbRef to 15.     // [deg]  the flip was tuned with this max gimbal (Stock + RSS logs: ±15°); a larger gimbal (measured at the flip start)
set slGimbMax  to 0.         // [deg]  measured max gimbal: range·limit of the SL engines at the flip start (log)
set slFlipGimbK to 1.        // [-]    flip pitch input scale: tuned authority / authority at full input (<= 1)
set slActuateMax to 15.      // [deg]  full actuate-out travel of the SEP Raptor
set slActuateTxt to "".      // per engine: actuate-out angle toward the CoM set before the flip (log)
set slFlipE     to 0.        // [deg]  flip: remaining pitch angle (log)
set slFlipEY    to 0.        // [deg]  flip: target out of the flip plane (log)
set slQY        to 0.        // [deg/s] flip: filtered body yaw rate
set slFlipARatio to 1.       // [-]    flip: measured / modelled pitch authority
set slFlipQPrev  to 0.       // [deg/s] flip: body pitch rate of the last tick
set slFlipUPrev  to 0.       // [-]    flip: pitch input of the last tick
set slFlipTA     to 0.       // [s]    flip: time the nose still needs to reach the target (look-ahead of the horizontal law)
set slFlipYawT  to 1*Scale^0.5.        // [s]    flip yaw hold: wanted rate = error / slFlipYawT ...
set slFlipYawW  to 10.       // [deg/s] ... at most this
set slFlipYawSign to 1.      // [-]    kOS: +yaw = nose toward starvector (flip it if the flip yaw runs away)
set slFlipRollT   to 1.5*Scale^0.5.    // [s]    flip roll hold: wanted roll rate = roll error / slFlipRollT ... (Dec-14 logs: free roll drifted ~6°/s, 50° by the 8 s timeout -> pitch moved the nose sideways)
set slFlipRollW   to 10.     // [deg/s] ... at most this
set slFlipKr      to 0.1.    // [1/(deg/s)] roll rate-loop gain
set slFlipRollSign to -1.    // [-]    kOS: +roll = roll right, starvector turns toward -topvector (flip it if the flip roll runs away: flipER grows)
set slFlipStarRef to v(0,1,0). // [-]  flip: wanted starvector (perpendicular to the flip plane)
set slLastStar    to v(0,1,0).
set slQR          to 0.      // [deg/s] flip: filtered roll rate (+ = starvector toward topvector)
set slFlipER      to 0.      // [deg]  flip: roll error (log)
set slHVDes     to v(0,0,0). // [m/s]  horizontal speed the braking curve wants (log)
set slHandAng   to 15.       // [deg]  hand-over to SteeringManager below this error ... (6° was never met: both Dec-14 flips chased the target into the 8 s timeout and handed over at ~50 m)
set slHandRate  to 4.        // [deg/s] ... and below this rate (body rate or rate toward the target: Dec-14 the nose sat on a moving target at 0.9°/s body rate, chased it and timed out)
set slLead      to 0.5*Scale^0.5.
set slLeadVK    to 0.1.      // [-]    vertical lead at most this share of the vertical time constant (max(tgo, slTermTauV))
set slDistTau   to 0.7.
set slDistGainV to 0.5.
set slDistGainH to 0.14.
set slTiltMax   to 45.
set slTiltMin   to 30.        // [deg] tilt cone near the arms, also the braking tilt: aB = slHBrakeK·g·tan(this)
set slTiltH     to 6/(Scale^2).        // [ShipHeights] damp start
set slEndHeight to 1.5*Scale.
set slFloor     to -1.
set slGateH     to 1.0*ShipHeight. // [m]   the burn ends this far above slEndHeight (the aft is then still above the arms) ... (0 = burn straight to slEndHeight)
set slGateVS    to 8*Scale^0.5. // [m/s]  ... sinking at this speed; below, the reference sinks with constant decel to -CatchVS at slEndHeight
set slTCatch    to 0.            // [s]    time left to slEndHeight on the reference (burn + gate segment)
set slHBrakeK  to 0.64*Scale^0.5.     // [-]   horizontal: braking curve with this share of g·tan(slTiltMin) (what the tilt cone surely gives near the tower)
set slHTauP    to 1.9*Scale^0.32.   // [s]  ... close in: wanted closing speed = distance / slHTauP 
set slHTauV    to 2.2*Scale^0.18. // [s]  ... speed error -> accel time constant (FLIP; BRK: at least slBrkTauVMin)
set slHTauVUse to slHTauV.      // [s]  used speed time constant (log)
set slHLag     to 0.5*Scale^0.5. // [s]  ... distance taken where the attitude lag still carries the ship, while closing in
set slHLagAway to 2*Scale^0.5. // [s]  ... and while moving away from the catch point (braking an overshoot: the long look-ahead brakes harder)
set slHAwayRef to 10*Scale.      // [m²/s] blend: away share = clamp(hVel·hRel / slHAwayRef, 0..1) (continuous through vx = 0 and through the catch point)
set slHLook    to 0.            // [s]  used look-ahead (log)
set slTrimTau  to 3.            // [s]  engine out (2 or 1 SL engines): measured steady gimbal trim (thrust incl. gimbal vs nose), filtered this slow ...
set slTrimMax  to 6.            // [deg] ... at most this; the nose is pointed so that the trimmed thrust (not the nose) is on the command (0 = off: geometric thrust axis only)
set slTrimVec  to v(0,0,0).     // [-]  lateral part of the thrust direction relative to the nose (sin of the trim angle)
set slTrimOn   to false.
set slHFFK     to 1.         // [-]    BRK: feedforward along the braking curve, so the speed loop does not trail it by tauV (0 = off)
set slHFFMaxK  to 2.         // [-]    ... at most this × the braking accel slHBrakeK·g·tan(slTiltMin)
set slHFF      to v(0,0,0).  // [m/s²] ... (log)
set slFlipTiltB to 20.       // [deg]  FLIP keeps its old braking curve (slHBrakeK·g·tan(this)): flip and LngLatOffset stay as tuned
// after the flip, two phases:
// GO : hold the thrust tilt of the handover until braking from now on (tilt over to the braking tilt at slBrkW, brake at aB,
//      back to vertical at slBrkWRet) would stop slGoPast beyond the catch point, or until that brake needs all the time to the hold height
// BRK: braking curve that ends vertical: brake at aB, then the decel ramps to 0 while the nose comes back up (slBrkWRet)
set slHPhase   to "FLIP".
set slGoTan    to v(0,0,0).  // [-]    held tan(tilt) vector (horizontal)
set slGoPast   to 0.5*Scale.   // [m]    GO aims the stop of the vertical ship this far from the catch point toward the tower (BRK takes it back)
set slBrkW     to 8.         // [deg/s] planned tilt-over from the held tilt to the braking tilt (slew cap only for that, when GO ends at the aim point)
set slBrkWLag  to 14.        // [deg/s] how fast the NOSE turns (GO plan, BRK prediction, curve lag, tilt cap; the BRK command slews no faster)
set slBrkTDelay to 1.3.      // [s]    nose model: holds this long, then turns at the command rate (brkW) - fitted on the time to vertical after GO -> BRK
set slBrkSlow  to false.     // the slow tilt-over is running
set slBrkWRet  to 6.         // [deg/s] back to vertical at the end of the brake (the decel ramps aB -> 0 meanwhile)
set slBrkTauEnd to 0.6.      // [s]    last metres: speed at most distance / this
set slBrkSwingK to 1.        // [-]    GO/BRK plan for where the nose will be once vertical (nose + L·sin(tilt) forward; 0 = the nose as it is now)
set slGoErr    to 0.         // [m]    planned stop - aim point, along the current motion (log)
set slGoRet    to false.     // that is happening (log)
set slGoTMin   to 0.4.       // [s]    GO holds at least this long after the flip
set slGoT0     to 0.
set slGoSimDt  to 0.1.       // [s]    GO: the end-point simulation runs this often
set slGoSimNext to 0.
set slGoSimDir to 0.
set slGoSimD   to 0.         // [m]    distance (toward the aim) until vertical at v = 0 if the turn started now
set slGoSimT   to 0.         // [s]    ... and the time it takes
set slBrkPipe  to v(0,0,0).  // [m/s]  BRK: speed still added until the nose is back up and not turning (log)
set slBrkTauVMin to 2.5*Scale^0.2. // [s] BRK: speed loop at least this slow (the thrust follows the command 1.0-1.7 s late, Dec-18 Stock)
set slBrkKickK to 0.57*Scale. // [s²]   gimbal kick: thrust tilt = nose tilt - slBrkKickK·(nose angular accel) 
                              //         GO plan and BRK prediction: every change of the nose tip rate kicks the speed by -aZ·slBrkKickK·Δtip'
                              //         (start and stop of a turn cancel in speed, not in distance)
set slBrkHMaxK to 2.         // [-]    BRK: horizontal accel at most this × aB (0 = only the tilt cone and the unwind time)
set slBrkVertPos to v(0,0,0). // [m]   BRK: nose point once the ship is vertical (predicted)
set slNoseTipRate to v(0,0,0).  // [1/s] filtered rate of the nose tip vector (tan of the tilt, horizontal)
set slNoseTipLast to v(0,0,0).
set slNoseTipT    to 0.
set slBrkLag   to 0.         // [s]    BRK: time to reach the braking tilt (log)
set slArms     to false.     // on the arms (from the 2 -> 1 engine switch, below slArmsH above the arms, or all engines off): no position guidance, the arms take the rest
set slArmsH    to 0.3*Scale. // [m]    on the arms below this height above the arms
set slArmsW    to 3.         // [deg/s] the nose command creeps to its goal at most this fast (no overshoot) ...
set slArmsTLook to 1.        // [s]    ... and stays within slArmsW·this of the nose (an arm impulse moves the command along, the steering does not fight it)
set slArmsTilt to 3.         // [deg]  goal: vertical, with engines on at most this tilt to stop the speed toward the arms (facing:topvector; the arms take the rest)
set slArmsTauV to 1.5.       // [s]    ... speed toward the arms -> accel time constant
set slArmsKd   to 0.5.       // [s]    only nose rate above slArmsW is damped: command - slArmsKd·(excess tip rate)
set slArmsDMax to 8.         // [deg]  ... at most this far
set slArmsTau  to 0.15.      // [s]    nose tip rate filter
set slArmsRate to v(0,0,0).  // [1/s]  filtered horizontal nose tip rate
set slArmsLastFw to v(0,0,0).
set slArmsDir  to v(0,0,0).  // shaped nose command
set slTAxOff   to 0.            // [deg] geometric thrust-axis offset (log)
set slDropOk   to true.     // [-]   1st engine shutdown allowed: two engines can still stop the sink in the height left (FLIP: never)
set slTermTauV to 2.4.
set slHoldR    to 2*Scale.   // [m]   TERM: hold the height above the arms while the catch point is farther than this ...
set slHoldTMax to 4*Scale^0.3.         // [s]   ... for at most this long (also keeps the 2nd engine on while holding)
set slHolding  to false.
set slHoldTime to 0.
set slThrRate  to 2.    // [1/s] max throttle change per second
set slTgoK      to 1.3.      // [-]    burn time = slTgoK*2*dz/S (1 = constant decel, 2 = old Klumpp 4*dz/S) ...
set slHNeedK    to 0.6.      // [-]    ... but at least the time the horizontal correction needs, planned with this share of ...
set slHNeedTilt to 25.       // [deg]  ... the horizontal accel at this tilt ...
set slHNeedMarg to 3.        // [s]    ... plus this margin (attitude response)
set slGimbModel to true.     // [-]    disturbance estimate with the real thrust vector (measured gimbal deflection + engine spool-up)
set slGimbSign  to 1.        // [-]    -1 if the debug arrow shows the gimbal deflection the wrong way
set slGimbAuto  to true.     // [-]    set slGimbSign from the flip (gimbal reading vs own pitch command)
set slGimbCorr  to 0.
set slSlewW     to 8.        // [deg/s]  thrust direction shaping near the tower ... (what the ship follows there: 7-9°/s measured)
set slSlewA     to 8.        // [deg/s²] ...
set slSlewWHi   to 100.      // [deg/s]  ... and from slTiltH ShipHeights up (linear in between)
set slSlewAHi   to 100.      // [deg/s²]
set slDebugDraw to false.    // [-]    arrows: green = commanded thrust, yellow = real thrust incl. gimbal
set slCmdDir    to v(0,0,1).
set slCmdTip    to v(0,0,0).
set slThrActual to v(0,0,0).
set slGActive    to false.
set slTowerRef  to false.
set slPhase     to "FLIP".
set slTgo       to 0.
// landing log (second file, same switch and time base as the ReGuid log)
set slLogFile   to "0:/LandBurnLog.csv".
set slLogPeriod to 0.2.      // [s]    row interval (flip, burn, terminal)
set slLogLast   to 0.
set slLogT0     to -1.
set slLogE1     to v(0,0,0). // [-]    along-track axis: the bellyflop's final line (reE1Term), else the nose heading at the flip start
set slLogAF     to v(0,0,0). // [m/s²] measured specific force (surface frame), filtered for the log
set slLogPhase  to "".
set slLogLzLat  to 0.
set slLogLzLng  to 0.
set slLogAbort  to false.


// ---------- helpers ----------
function slToSurf {
    parameter vec.
    return v(vdot(vec, up:vector), vdot(vec, north:vector), vdot(vec, vcrs(up:vector, north:vector))).
}
function slFromSurf {
    parameter c.
    return up:vector*c:x + north:vector*c:y + vcrs(up:vector, north:vector)*c:z.
}

function slThrustAxis {
    local sumF is 0.
    local sumP is v(0,0,0).
    for eng in SLEngines {
        if eng:hassuffix("thrust") {
            local f is eng:thrust.
            set sumF to sumF + f.
            set sumP to sumP + eng:position*f.
        }
    }
    if sumF < 1 return facing:forevector.
    return (ship:position - sumP/sumF):normalized.
}

function slThrustActual {    // [m/s²] real thrust acceleration: each engine's thrust along its gimbal-deflected axis
    local fwdVec  is facing:forevector.
    local topVec  is facing:topvector.
    local starVec is facing:starvector.
    local thrustSum is v(0,0,0).
    for slEngine in SLEngines {
        if slEngine:hassuffix("thrust") {
            local engThrust is slEngine:thrust.
            if engThrust > 0.1 {
                local engDir is fwdVec.
                if slGimbModel and slEngine:hassuffix("hasgimbal") {
                    if slEngine:hasgimbal {
                        local engGimbal is slEngine:gimbal.
                        local gimbRange is engGimbal:range.
                        if engGimbal:hassuffix("limit") set gimbRange to gimbRange*engGimbal:limit/100.
                        local gimbPitch is engGimbal:pitchangle.                 // [-1..1] actuation
                        local gimbYaw   is engGimbal:yawangle.
                        if abs(gimbPitch) > 1.01 or abs(gimbYaw) > 1.01 set gimbRange to 1.   // already degrees
                        // + pitch actuation turns the nose toward topvector -> the thrust at the tail points toward -topvector
                        set engDir to (fwdVec - topVec*slGimbSign*tan(gimbPitch*gimbRange) - starVec*slGimbSign*tan(gimbYaw*gimbRange)):normalized.
                    }
                }
                set thrustSum to thrustSum + engDir*engThrust.
            }
        }
    }
    return thrustSum/max(ship:mass, 0.001).
}

function slRefPoint {
    if not AFTONLY local p is FLflap:position.
    else local p is Nose:position.
    return ship:position + facing:forevector*vdot(p - ship:position, facing:forevector).
}

function slHeightAboveArms {     // RadarAlt is already measured from the arms when a tower is the target (SetRadarAltitude: ArmsHeight; later the flap-vs-arms lock)
    return RadarAlt.                // (it subtracted MZHeight again until slTowerRef: 60 m too low in the first half of the flip, Dec-14 Stock)
}

function slBrkV {      // [m/s] speed from which braking at brkAcc, then the decel ramping brkAcc -> 0 over brkTRamp (nose back up), stops in brkDist
    parameter brkDist, brkAcc, brkTRamp.
    if brkDist > brkAcc*brkTRamp^2/6 return sqrt(2*brkAcc*(brkDist - brkAcc*brkTRamp^2/24)).   // brake, then ramp: D = v²/2a + a·tr²/24
    return brkAcc/(2*brkTRamp)*(6*brkTRamp*max(0, brkDist)/brkAcc)^(2/3).                     // inside the ramp: D = a·t³/(6·tr), v = a·t²/(2·tr)
}

function slBrkD {      // [m] stop distance of that profile from brkSpeed
    parameter brkSpeed, brkAcc, brkTRamp.
    if brkSpeed >= brkAcc*brkTRamp/2 return brkSpeed^2/(2*brkAcc) + brkAcc*brkTRamp^2/24.
    local rampT is sqrt(2*brkTRamp*max(0, brkSpeed)/brkAcc).
    return brkAcc*rampT^3/(6*brkTRamp).
}

function slBrkVLag {   // [m/s] as slBrkV, but the braking tilt is reached only after brkTLag: brkTLag·v + D(v) = brkDist (bisection)
    parameter brkDist, brkAcc, brkTRamp, brkTLag.
    local lagHi is slBrkV(brkDist, brkAcc, brkTRamp).
    if brkTLag < 0.01 return lagHi.
    local lagLo is 0.
    from { local lagIt is 0. } until lagIt >= 12 step { set lagIt to lagIt + 1. } do {
        local lagMid is 0.5*(lagLo + lagHi).
        if lagMid*brkTLag + slBrkD(lagMid, brkAcc, brkTRamp) > brkDist set lagHi to lagMid.
        else set lagLo to lagMid.
    }
    return lagLo.
}

function slTransStop { // [m] distance to the stop while the accel goes linearly transAcc0 -> transAcc1 over transTime (the stop is inside it)
    parameter transSpeed, transAcc0, transAcc1, transTime.
    if transSpeed <= 0 return 0.
    local transC2 is (transAcc1 - transAcc0)/(2*max(0.01, transTime)).  // speed(t) = transSpeed + transAcc0·t + transC2·t²
    local transStopT is transTime.
    if abs(transC2) < 0.000001 {
        if transAcc0 < 0 set transStopT to min(transTime, -transSpeed/transAcc0).
    }
    else {
        local transDisc is transAcc0^2 - 4*transC2*transSpeed.
        if transDisc >= 0 {
            local transR1 is (-transAcc0 - sqrt(transDisc))/(2*transC2).
            local transR2 is (-transAcc0 + sqrt(transDisc))/(2*transC2).
            if transR1 > 0 and transR1 <= transTime set transStopT to transR1.
            if transR2 > 0 and transR2 < transStopT set transStopT to transR2.
        }
    }
    return transSpeed*transStopT + transAcc0*transStopT^2/2 + transC2*transStopT^3/3.
}

function slGoSimEnd {  // [m] distance (toward the aim) until the ship is vertical at v = 0 if the turn to the braking tilt starts now; sets slGoSimT
    // 1-D, 0.1 s steps: the nose holds for simDelay, then turns at simW to -simTiltB; unwinds to 0 instead once the speed left is what the way
    // back to vertical takes off; on the braking tilt the brake curve slBrkD finishes it.
    // Gimbal kick (fitted law, as the BRK prediction): thrust tip = nose tip - simKickK·tip'' -> each change of the nose tip rate kicks the speed
    // by -aZ·simKickK·Δtip' (start and stop of a turn cancel in speed; the speed carried meanwhile moves the stop)
    parameter simSpeed, simPhi, simAZ, simBrk, simTiltB, simW, simDelay, simKickK, simTRet.
    local simX is 0.
    local simT is 0.
    local simDt is 0.1.
    local simTgt is -simTiltB.
    local simTipRate is 0.                                                   // [1/s] nose tip rate
    from { local simI is 0. } until simI >= 80 step { set simI to simI + 1. } do {
        local simPhiOld is simPhi.
        if simT >= simDelay {
            // unwind once the way back up (area + pending stop kick) takes off the speed left
            if simPhi < 0 and simSpeed <= simAZ*(tan(-simPhi)*(-simPhi/simW)/2 - simKickK*simTipRate) set simTgt to 0.
            local simStep is simW*simDt.
            if abs(simTgt - simPhi) <= simStep set simPhi to simTgt.
            else if simTgt > simPhi set simPhi to simPhi + simStep.
            else set simPhi to simPhi - simStep.
        }
        local simTipRateNew is (tan(simPhi) - tan(simPhiOld))/simDt.
        set simSpeed to simSpeed - simAZ*simKickK*(simTipRateNew - simTipRate).
        set simTipRate to simTipRateNew.
        local simAcc is simAZ*tan(max(-80, min(80, simPhi))).
        set simX to simX + simSpeed*simDt + simAcc*simDt^2/2.
        set simSpeed to simSpeed + simAcc*simDt.
        set simT to simT + simDt.
        if simT >= simDelay {
            if simPhi = -simTiltB and simSpeed > 0 {
                // on the braking tilt: the stop kick of the turn is still to come (+aZ·k·tip'), then the curve
                local simV is simSpeed + simAZ*simKickK*simTipRate.
                set slGoSimT to simT + max(0, simV)/simBrk + simTRet.
                return simX + slBrkD(max(0, simV), simBrk, simTRet).
            }
            if (simTgt = 0 and simPhi = 0) or (simSpeed <= 0 and simPhi <= 0) {
                set slGoSimT to simT.
                return simX.
            }
        }
    }
    set slGoSimT to simT.
    return simX.
}

function slTarget {
    return landingzone:position - (TowerHeadingVector*angleAxis(8.5, up:vector)):normalized * 1.2*(Scale^1.2).
}

function slSolveTgo {
    parameter dz, S, c.
    if dz <= 0 return slTermTauV.
    set S to max(S, 1).
    local D is 36*S^2 - 48*c*dz.
    if D < 0 return 4*dz/S.
    return 24*dz/(6*S + sqrt(D)).
}

function slLogAxes {      // [e1, e2] horizontal along-track / cross-track axes, same convention as the ReGuid TERM log (x, y)
    local upV is up:vector.
    local e1 is slLogE1.
    if (defined reE1Term) and reE1Term:mag > 0.5 set e1 to reE1Term.
    set e1 to vxcl(upV, e1).
    if e1:mag < 0.01 set e1 to vxcl(upV, facing:forevector).
    if e1:mag < 0.01 set e1 to north:vector.
    set e1 to e1:normalized.
    return list(e1, vxcl(upV, vcrs(upV, e1)):normalized).
}

function slLogHead {
    if slLogT0 < 0 {
        set slLogT0 to time:seconds.
        if (defined reLogT0) set slLogT0 to reLogT0.                  // same time base as ReGuidLog.csv
        if reLogClear and exists(slLogFile) deletepath(slLogFile).
        LOG ("# LandBurn log " + timestamp():calendar + " " + timestamp():clock + " | body " + body:name + " | Scale " + Scale + " | mass " + round(ship:mass,1) + " t | ShipHeight " + round(ShipHeight,1) + " | MZHeight " + round(MZHeight,1) + " | TargetOLM " + TargetOLM + " | CatchVS " + CatchVS + " | ThrottleMin " + ThrottleMin
            + " | FlipThrMin " + slFlipThrMin + " | FlipTWRMax " + slFlipTWRMax + " | FlipTCorr " + slFlipTCorr + " | FlipTCMin " + slFlipTCMin + " | FlipXLong " + round(slFlipXLong,1) + " | Lead " + slLead + " | DistTau " + slDistTau + " | DistGainV " + slDistGainV + " | DistGainH " + slDistGainH
            + " | HBrakeK " + slHBrakeK + " | HTauP " + round(slHTauP,2) + " | HTauV " + round(slHTauV,2) + " | BrkTauV " + round(max(slHTauV, slBrkTauVMin),2) + " | BrkWLag " + slBrkWLag + " | BrkKickK " + round(slBrkKickK,2) + " | BrkTDelay " + slBrkTDelay + " | HLag " + round(slHLag,2) + "/" + round(slHLagAway,2) + " | TiltMin " + slTiltMin + " | TiltMax " + slTiltMax + " | TiltH " + slTiltH + " | TermTauV " + slTermTauV + " | TrimTau/Max " + slTrimTau + "/" + slTrimMax + " | HoldR " + slHoldR + "/" + slHoldTMax + "s" + " | TgoK " + slTgoK + " | HNeedK " + slHNeedK + " | HNeedTilt " + slHNeedTilt + " | GimbModel " + slGimbModel + " | GimbAuto " + slGimbAuto + " | Gimb " + round(slGimbMax, 1) + " deg (flip x" + round(slFlipGimbK, 2) + " to " + slFlipGimbRef + ")"
            + " | HandAng " + slHandAng + " | FlipYawT " + slFlipYawT + " | FlipYawSign " + slFlipYawSign + " | FlipRollSign " + slFlipRollSign + " | FlipLead " + slFlipLead + " | FlipAd " + slFlipAdLo + "-" + slFlipAdHi + " | FlipPredMax " + slFlipPredMax + " | Gate " + round(slGateH, 1) + " m @ " + round(slGateVS, 1) + " m/s | SlewW " + slSlewW + "/" + slSlewWHi + " | LngLatOffset " + round(LngLatOffset,1) + " | ipu " + config:ipu) to slLogFile.
        LOG "t,phase,alt,radar,hArms,dz,vz,S,x,y,vx,vy,xLz,yLz,tgo,thr,thrPlan,cap,aMax,aCmdX,aCmdY,aCmdZ,aThrX,aThrY,aThrZ,hMax,tiltLim,cmdTiltX,cmdTiltY,fwdTiltX,fwdTiltY,thrTiltX,thrTiltY,thrAcc,dX,dY,dZ,fX,fY,fZ,fTop,fStar,thrTop,thrStar,gimbP,gimbY,gSign,gCorr,flipE,flipW,flipQ,ctlP,errP,errY,errR,lngErr,latErr,LSE,abort,vDesX,vDesY,dropOk,nEng,flipEY,ctlY,flipAR,flipTA,flipER,ctlR,hold,hLook,tAxOff,trimX,trimY,tauV,ffX,ffY,arms,hPh,goErr,brkLag,brkSlow,goRet,goSimT,pipe,pipeX,pipeY,vrtX,vrtY,tCatch,hRef" to slLogFile.
    }
}

function slLogEv {                                   // event line
    parameter logMessage.
    if not reLogOk() return.
    slLogHead().
    LOG ("# " + round(time:seconds - slLogT0, 2) + " " + logMessage) to slLogFile.
}

function slLogState {                               // short state text for the events
    local ax is slLogAxes().
    local relT is vxcl(up:vector, slRefPoint() - slTarget()).
    local vS is velocity:surface.
    return "alt " + round(altitude) + " m, radar " + round(RadarAlt) + " m, vz " + round(verticalspeed, 1) + " m/s, vx/vy " + round(vdot(vS, ax[0]), 1) + "/" + round(vdot(vS, ax[1]), 1) + " m/s, x/y " + round(vdot(relT, ax[0]), 1) + "/" + round(vdot(relT, ax[1]), 1) + " m".
}

function slLogRow {                                 // one row every slLogPeriod
    parameter logDz, logVz, logS, logACmd, logAThr, logHMax, logTilt, logAMax.
    if not reLogOk() return.
    if time:seconds < slLogLast + slLogPeriod return.
    set slLogLast to time:seconds.
    slLogHead().
    local upV is up:vector.
    local ax is slLogAxes().
    local e1 is ax[0].  local e2 is ax[1].
    local relT  is vxcl(upV, slRefPoint() - slTarget()).
    local relLz is vxcl(upV, slRefPoint() - landingzone:position).
    local vS is velocity:surface.
    local fwdV is facing:forevector.  local topV is facing:topvector.  local starV is facing:starvector.
    local specF is slFromSurf(slLogAF).
    local distW is slFromSurf(slDist).
    local gimbP is 0.  local gimbY is 0.  local gimbF is 0.  local logEngN is 0.
    for logEng in SLEngines {
        if logEng:hassuffix("thrust") { if logEng:thrust > 0.1 set logEngN to logEngN + 1. }
        if logEng:hassuffix("thrust") and logEng:hassuffix("hasgimbal") {
            if logEng:hasgimbal and logEng:thrust > 0.1 {
                local logGimb is logEng:gimbal.
                local logRange is logGimb:range.
                if logGimb:hassuffix("limit") set logRange to logRange*logGimb:limit/100.
                if abs(logGimb:pitchangle) > 1.01 or abs(logGimb:yawangle) > 1.01 set logRange to 1.
                set gimbP to gimbP + logGimb:pitchangle*logRange*logEng:thrust.
                set gimbY to gimbY + logGimb:yawangle*logRange*logEng:thrust.
                set gimbF to gimbF + logEng:thrust.
            }
        }
    }
    if gimbF > 0 { set gimbP to gimbP/gimbF. set gimbY to gimbY/gimbF. }
    local errP is 0.  local errY is 0.  local errR is 0.
    if slPhase <> "FLIP" { set errP to steeringmanager:pitcherror. set errY to steeringmanager:yawerror. set errR to steeringmanager:rollerror. }
    local logLngErr is 0.  local logLatErr is 0.
    if (defined LngLatErrorList) and LngLatErrorList:typename = "List" and LngLatErrorList:length > 1 { set logLngErr to LngLatErrorList[0]. set logLatErr to LngLatErrorList[1]. }
    LOG (round(time:seconds - slLogT0, 2) + "," + slPhase + "," + round(altitude, 1) + "," + round(RadarAlt, 1) + "," + round(slHeightAboveArms(), 1) + "," + round(logDz, 1) + "," + round(logVz, 2) + "," + round(logS, 2)
        + "," + round(vdot(relT, e1), 2) + "," + round(vdot(relT, e2), 2) + "," + round(vdot(vS, e1), 2) + "," + round(vdot(vS, e2), 2) + "," + round(vdot(relLz, e1), 2) + "," + round(vdot(relLz, e2), 2)
        + "," + round(slTgo, 2) + "," + round(slThrot, 3) + "," + round(slFlipU, 3) + "," + round(slFlipCap, 3) + "," + round(logAMax, 2)
        + "," + round(vdot(logACmd, e1), 2) + "," + round(vdot(logACmd, e2), 2) + "," + round(vdot(logACmd, upV), 2) + "," + round(vdot(logAThr, e1), 2) + "," + round(vdot(logAThr, e2), 2) + "," + round(vdot(logAThr, upV), 2) + "," + round(logHMax, 2) + "," + round(logTilt, 1)
        + "," + round(arctan2(vdot(slCmdDir, e1), vdot(slCmdDir, upV)), 2) + "," + round(arctan2(vdot(slCmdDir, e2), vdot(slCmdDir, upV)), 2)
        + "," + round(arctan2(vdot(fwdV, e1), vdot(fwdV, upV)), 2) + "," + round(arctan2(vdot(fwdV, e2), vdot(fwdV, upV)), 2)
        + "," + round(arctan2(vdot(slThrActual, e1), max(0.001, vdot(slThrActual, upV))), 2) + "," + round(arctan2(vdot(slThrActual, e2), max(0.001, vdot(slThrActual, upV))), 2) + "," + round(slThrActual:mag, 2)
        + "," + round(vdot(distW, e1), 2) + "," + round(vdot(distW, e2), 2) + "," + round(vdot(distW, upV), 2)
        + "," + round(vdot(specF, e1), 2) + "," + round(vdot(specF, e2), 2) + "," + round(vdot(specF, upV), 2) + "," + round(vdot(specF, topV), 2) + "," + round(vdot(specF, starV), 2)
        + "," + round(vdot(slThrActual, topV), 2) + "," + round(vdot(slThrActual, starV), 2) + "," + round(gimbP, 2) + "," + round(gimbY, 2) + "," + slGimbSign + "," + round(slGimbCorr, 3)
        + "," + round(slFlipE, 1) + "," + round(slW, 2) + "," + round(slQ, 2) + "," + round(ship:control:pitch, 3) + "," + round(errP, 2) + "," + round(errY, 2) + "," + round(errR, 2)
        + "," + round(logLngErr, 1) + "," + round(logLatErr, 1) + "," + LandSomewhereElse + "," + cAbort
        + "," + round(vdot(slHVDes, e1), 2) + "," + round(vdot(slHVDes, e2), 2) + "," + slDropOk + "," + logEngN + "," + round(slFlipEY, 1) + "," + round(ship:control:yaw, 3) + "," + round(slFlipARatio, 2) + "," + round(slFlipTA, 2) + "," + round(slFlipER, 1) + "," + round(ship:control:roll, 3) + "," + slHolding + "," + round(slHLook, 2) + "," + round(slTAxOff, 2) + "," + round(arcsin(min(1, max(-1, vdot(slTrimVec, e1)))), 2) + "," + round(arcsin(min(1, max(-1, vdot(slTrimVec, e2)))), 2) + "," + round(slHTauVUse, 2) + "," + round(vdot(slHFF, e1), 2) + "," + round(vdot(slHFF, e2), 2) + "," + slArms + "," + slHPhase + "," + round(slGoErr, 1) + "," + round(slBrkLag, 2) + "," + slBrkSlow + "," + slGoRet + "," + round(slGoSimT, 2) + "," + round(slBrkPipe:mag, 2) + "," + round(vdot(slBrkPipe, e1), 2) + "," + round(vdot(slBrkPipe, e2), 2) + "," + round(vdot(slBrkVertPos, e1), 1) + "," + round(vdot(slBrkVertPos, e2), 1) + "," + round(slTCatch, 2) + "," + round(slHT, 1)) to slLogFile.
}

function slLogWatch {                               // events: phase changes, target moves, abort
    if slPhase <> slLogPhase {
        if slLogPhase = "" {
            local evErr is "-".
            if (defined LngLatErrorList) and LngLatErrorList:typename = "List" and LngLatErrorList:length > 1 set evErr to round(LngLatErrorList[0]) + "/" + round(LngLatErrorList[1]).
            slLogEv("FLIP start: " + slLogState() + ", aMax " + round(max(ship:availablethrust, 0.001)/ship:mass, 1) + " m/s², TWR cap " + round(slFlipCap, 2) + ", Lng/Lat err " + evErr + " m, off-target " + LandSomewhereElse + ", flip plane vs final line " + round(vang(slFlipHDir, slLogAxes()[0]), 1) + " deg").
        }
        else if slPhase = "BURN" slLogEv("FLIP -> BURN after " + round(time:seconds - slFlipT0, 1) + " s: " + slLogState() + ", pitch err " + round(slFlipE, 1) + " deg, rate " + round(slW, 1) + " deg/s, gimbal sign " + slGimbSign + " (check " + round(slGimbCorr, 2) + "), tgo " + round(slTgo, 1) + " s").
        else slLogEv(slLogPhase + " -> " + slPhase + ": " + slLogState() + ", tgo " + round(slTgo, 1) + " s").
        set slLogPhase to slPhase.
        set slLogLzLat to landingzone:lat.  set slLogLzLng to landingzone:lng.
    }
    if abs(landingzone:lat - slLogLzLat) > 1e-7 or abs(landingzone:lng - slLogLzLng) > 1e-7 {
        local ax is slLogAxes().
        local lzJump is vxcl(up:vector, landingzone:position - latlng(slLogLzLat, slLogLzLng):position).
        slLogEv("target moved by " + round(vdot(lzJump, ax[0]), 1) + " m along / " + round(vdot(lzJump, ax[1]), 1) + " m across: " + slLogState()).
        set slLogLzLat to landingzone:lat.  set slLogLzLng to landingzone:lng.
    }
    if (cAbort or LandSomewhereElse) and not slLogAbort {
        set slLogAbort to true.
        slLogEv("abort/off-target (cAbort " + cAbort + ", LandSomewhereElse " + LandSomewhereElse + "): " + slLogState()).
    }
}

function slFlipPlan {     // flip throttle (v13): predict the rest of the flip, put thrust where it brakes most per metre of push; TWR cap unless the braking is needed
    // 2D in the flip plane: fpPosX along slFlipHDir (+ = past the tower), fpPosZ = height above the catch point
    // step k at throttle u: dvx = a*u*sin(phi)*dt, dvz = a*u*cos(phi)*dt -> thrust late in the flip (phi small) brakes, early it pushes
    parameter pAngErr, pRate, pPhi0, pPhiF, pPosX, pPosZ, pVelX, pVelZ, pAccMax, pDrag0, pThrLo, pThrCap.
    local fpGrav  is body:mu/body:position:sqrmagnitude.
    local fpStep is slFlipDts.
    local fpAng0  is max(pAngErr, 0.001).
    local fpPosX is pPosX.  local fpPosZ is pPosZ.  local fpVelX is pVelX.  local fpVelZ is pVelZ.
    local fpAngLeft is pAngErr.  local fpRate is pRate.  local fpTime is 0.
    local fpSpeed0  is max(1, sqrt(fpVelX^2 + fpVelZ^2)).
    local fpSinB0 is max(0.05, 1 - ((sin(pPhi0)*(-fpVelX) + cos(pPhi0)*(-fpVelZ))/fpSpeed0)^2).
    local fpAlphaU  is slFlipAlpha*min(1, slFlipAeroA + (1 - slFlipAeroA)*pThrLo/slFlipThrRef).
    local fpTimeEnd is max(fpStep, slFlipTMax - (time:seconds - slFlipT0)).
    local fpListSin is list().  local fpListCos is list().  local fpListTime is list().
    until fpAngLeft <= 0.5*slHandAng or fpTime >= fpTimeEnd {
        local fpPhi is pPhiF + (pPhi0 - pPhiF)*max(0, fpAngLeft)/fpAng0.
        local fpSinPhi is sin(fpPhi).  local fpCosPhi is cos(fpPhi).
        local fpSpeed  is max(1, sqrt(fpVelX^2 + fpVelZ^2)).
        local fpWindX is -fpVelX/fpSpeed.  local fpWindZ is -fpVelZ/fpSpeed.                              // relative wind direction
        local fpCosBeta is fpSinPhi*fpWindX + fpCosPhi*fpWindZ.
        local fpDragAcc is pDrag0*(fpSpeed/fpSpeed0)^2.
        local fpNormAcc is slFlipKN*fpDragAcc*max(0, 1 - fpCosBeta^2)/fpSinB0.                       // [m/s²] cross-flow normal force (belly)
        local fpNormX is fpWindX - fpCosBeta*fpSinPhi.  local fpNormZ is fpWindZ - fpCosBeta*fpCosPhi.
        local fpNormMag is max(0.001, sqrt(fpNormX^2 + fpNormZ^2)).
        local fpAccX is pThrLo*pAccMax*fpSinPhi + fpNormAcc*fpNormX/fpNormMag + 0.12*fpDragAcc*fpWindX.
        local fpAccZ is pThrLo*pAccMax*fpCosPhi - fpGrav + fpNormAcc*fpNormZ/fpNormMag + 0.12*fpDragAcc*fpWindZ.
        set fpPosX  to fpPosX + fpVelX*fpStep + 0.5*fpAccX*fpStep^2.
        set fpPosZ  to fpPosZ + fpVelZ*fpStep + 0.5*fpAccZ*fpStep^2.
        set fpVelX to fpVelX + fpAccX*fpStep.
        set fpVelZ to fpVelZ + fpAccZ*fpStep.
        fpListSin:add(fpSinPhi).  fpListCos:add(fpCosPhi).  fpListTime:add(fpTime).
        local fpAngBrake is max(0, fpAngLeft - max(0, fpRate)*slFlipLead).                      // same rate law as the flip
        local fpRateRef is min(slFlipWMax, sqrt(2*slFlipKA*fpAlphaU*fpAngBrake)).
        set fpRate to fpRate + max(-fpAlphaU*fpStep, min(fpAlphaU*fpStep, fpRateRef - fpRate)).
        set fpAngLeft to fpAngLeft - fpRate*fpStep.
        set fpTime to fpTime + fpStep.
    }
    local fpSteps is fpListSin:length.
    if fpSteps = 0 return pThrLo.
    local fpTimeFlip is fpTime.
    local fpDrift is fpPosX + fpVelX*slFlipTH.                                            // [m]  drift past the tower after the flip
    local fpSinkS  is -(fpVelZ + CatchVS).                                                 // [m/s] sink speed at the end of the flip
    local fpZEnd   is max(1, fpPosZ).
    // sink-speed window at the end of the flip:
    //   fpSinkLo   = sqrt(2·(a·(ThrottleMin + marg) - g)·z): slower than this the burn can't use its throttle range (over-braked, floats)
    //   fpSinkStop = sqrt(2·(a·(1 - slThrMargin) - g)·z):     faster than this it can't stop
    local fpSinkLo   is sqrt(2*max(0, pAccMax*min(1, ThrottleMin + slFlipBurnMarg) - fpGrav)*fpZEnd).
    local fpSinkStop is sqrt(2*max(0.1, pAccMax*(1 - slThrMargin) - fpGrav)*fpZEnd).
    local fpSlowGap is fpSinkS - max(fpSinkLo, 2*fpZEnd/slFlipTCorr).                     // > 0: burn time after the flip < slFlipTCorr (comfort)
    local fpThrList is list().
    for fpIdx in range(fpSteps) { fpThrList:add(pThrLo). }
    // 1a) comfort: raise the latest (most upright) steps, but only up to the TWR cap, until the burn time is enough or the push reaches slFlipXLong
    local fpStepIdx is fpSteps - 1.
    until fpStepIdx < 0 or fpSlowGap <= 0 {
        local fpTimeRest   is fpTimeFlip - fpListTime[fpStepIdx] - 0.5*fpStep.
        local fpGainDrift  is pAccMax*fpStep*fpListSin[fpStepIdx]*(fpTimeRest + slFlipTH).
        local fpGainSlow   is pAccMax*fpStep*fpListCos[fpStepIdx]*(1 + 2*fpTimeRest/slFlipTCorr).
        local fpDu is min(max(0, pThrCap - fpThrList[fpStepIdx]), fpSlowGap/max(0.000001, fpGainSlow)).
        if fpGainDrift > 0.000001 set fpDu to min(fpDu, max(0, (slFlipXLong - fpDrift)/fpGainDrift)).
        set fpThrList[fpStepIdx] to fpThrList[fpStepIdx] + fpDu.
        set fpSlowGap to fpSlowGap - fpDu*fpGainSlow.
        set fpDrift to fpDrift + fpDu*fpGainDrift.
        if fpDu < 0.000001 and fpThrList[fpStepIdx] < pThrCap - 0.000001 break.               // push limit reached
        set fpStepIdx to fpStepIdx - 1.
    }
    // 1b) necessary: burn time >= slFlipTCMin and stoppable -> above the cap up to full throttle, latest steps first (push limit does not apply)
    local fpHardGap is fpSinkS - max(fpSinkLo, min(2*fpZEnd/slFlipTCMin, fpSinkStop)).
    for fpIdx in range(fpSteps) {
        local fpTimeRest is fpTimeFlip - fpListTime[fpIdx] - 0.5*fpStep.
        set fpHardGap to fpHardGap - (fpThrList[fpIdx] - pThrLo)*pAccMax*fpStep*fpListCos[fpIdx]*(1 + 2*fpTimeRest/slFlipTCMin).
    }
    set fpStepIdx to fpSteps - 1.
    until fpStepIdx < 0 or fpHardGap <= 0 {
        local fpTimeRest   is fpTimeFlip - fpListTime[fpStepIdx] - 0.5*fpStep.
        local fpGainDrift  is pAccMax*fpStep*fpListSin[fpStepIdx]*(fpTimeRest + slFlipTH).
        local fpGainHard   is pAccMax*fpStep*fpListCos[fpStepIdx]*(1 + 2*fpTimeRest/slFlipTCMin).
        local fpDu is min(1 - fpThrList[fpStepIdx], fpHardGap/max(0.000001, fpGainHard)).
        set fpThrList[fpStepIdx] to fpThrList[fpStepIdx] + fpDu.
        set fpHardGap to fpHardGap - fpDu*fpGainHard.
        set fpDrift to fpDrift + fpDu*fpGainDrift.
        set fpStepIdx to fpStepIdx - 1.
    }
    // 2) reach: still short of the tower -> raise the earliest (most tilted) steps, up to the TWR cap
    set fpStepIdx to 0.
    until fpStepIdx >= fpSteps or fpDrift >= 0 {
        local fpTimeRest  is fpTimeFlip - fpListTime[fpStepIdx] - 0.5*fpStep.
        local fpGainDrift is pAccMax*fpStep*fpListSin[fpStepIdx]*(fpTimeRest + slFlipTH).
        local fpDu is min(max(0, pThrCap - fpThrList[fpStepIdx]), -fpDrift/max(0.000001, fpGainDrift)).
        set fpThrList[fpStepIdx] to fpThrList[fpStepIdx] + fpDu.
        set fpDrift to fpDrift + fpDu*fpGainDrift.
        set fpStepIdx to fpStepIdx + 1.
    }
    set slFlipXM  to fpDrift.
    return fpThrList[0].
}

function EngineTest {
    set LaunchClamp to false.
    set LaunchDock to false.
    if ship:partsnamed("SEP.24.R1C"):length > 0 if not RSS set SLEThrust to 454. else set SLEThrust to 1814.
    if ship:partsnamed("FNB.R3.CENTER"):length > 0 if not RSS set SLEThrust to 672. else set SLEThrust to 2579.
    if ship:partsnamed("SLE.SS.TS"):length > 0 {
        set LaunchStand to ship:partsnamed("SLE.SS.TS")[0].
        set LaunchClamp to true.
    }
    else if ship:partsnamed("Starship.Massey.SFS"):length > 0 {
        set LaunchStand to ship:partsnamed("Starship.Massey.SFS")[0].
        set LaunchDock to true.
    }
    else if ship:partsnamed("Starship.Suborbital.Pad"):length > 0 {
        set LaunchStand to ship:partsnamed("Starship.Suborbital.Pad")[0].
        set LaunchDock to true.
    }
    else if ship:partsnamed("Starship.SQR3"):length > 0 {
        set LaunchStand to ship:partsnamed("Starship.SQR3")[0].
        set LaunchDock to true.
    }
    for x in range(0, LaunchStand:modules:length) {
        if LaunchStand:getmodulebyindex(x):hasaction("toggle fueling") or LaunchStand:getmodulebyindex(x):name:contains("ModuleGenerator") {
            set FuelingModuleNr to x.
            break.
        }
    }
    wait 0.2.
    if shipCH4 < 8 or shipLOX < 50 {
        hudtext("Fueling..",8,2,18,yellow,false).
        set Fueling to true.
        if LaunchStand:getmodulebyindex(FuelingModuleNr):HasEvent("Start Fueling") {
            LaunchStand:getmodulebyindex(FuelingModuleNr):DoEvent("Start Fueling").
        }
        until shipCH4 > 8 and shipLOX > 50 {
            for res in sCMNTank:resources {
                if res:name:contains("Ox") {
                    if shipLOX < 51 set res:enabled to true.
                    else set res:enabled to false.
                }
                if res:name:contains("Methane") {
                    if shipCH4 < 9 set res:enabled to true.
                    else set res:enabled to false.
                }
            }
            if FNBship {
                for res in Tank:resources {
                    if res:name:contains("Ox") {
                        if shipLOX < 51 set res:enabled to true.
                        else set res:enabled to false.
                    }
                    if res:name:contains("Methane") {
                        if shipCH4 < 9 set res:enabled to true.
                        else set res:enabled to false.
                    }
                }
                for res in sCH4Tank:resources {
                    if res:name:contains("Ox") {
                        if shipLOX < 51 set res:enabled to true.
                        else set res:enabled to false.
                    }
                    if res:name:contains("Methane") {
                        if shipCH4 < 9 set res:enabled to true.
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
    for res in sCMNTank:resources {
        set res:enabled to true.
    }
    if FNBship {
        for res in Tank:resources {
            set res:enabled to true.
        }
        for res in sCH4Tank:resources {
            set res:enabled to true.
        }
    }
    hudtext("Static Fire Test starting..",5,2,22,yellow,false).
    set missionTimer to time:seconds+10.
    wait 10.
    lock throttle to 0.8.
    if not SHipType:contains("SN") for eng in VACEngines {
        eng:activate.
        wait 0.1.
    } 
    wait 0.2.
    for eng in SLEngines {
        eng:activate.
        wait 0.1.
    } 
    wait 5.
    if not SHipType:contains("SN") for eng in VACEngines {
        eng:shutdown.
        wait 0.2.
    } 
    wait 2.
    for eng in SLEngines {
        eng:shutdown.
        wait 0.2.
    } 
    lock throttle to 0.
    unlock throttle.
    hudtext("Static Fire Test complete..",5,2,18,green,false).
    set StaticFireFinished to true.
}

function HighAltitudeFlightTest {
    sas off.
    local stopRCS to false.
    set LaunchClamp to false.
    set LaunchDock to false.
    if ship:partsnamed("SEP.24.R1C"):length > 0 if not RSS set SLEThrust to 454. else set SLEThrust to 1814.
    if ship:partsnamed("FNB.R3.CENTER"):length > 0 if not RSS set SLEThrust to 672. else set SLEThrust to 2579.
    if ship:partsnamed("SLE.SS.TS"):length > 0 {
        set LaunchStand to ship:partsnamed("SLE.SS.TS")[0].
        set LaunchClamp to true.
    }
    else if ship:partsnamed("SLE.SS.DS"):length > 0 {
        set LaunchStand to ship:partsnamed("SLE.SS.DS")[0].
        set LaunchClamp to true.
    }
    else if ship:partsnamed("Starship.Massey.SFS"):length > 0 {
        set LaunchStand to ship:partsnamed("Starship.Massey.SFS")[0].
        set LaunchDock to true.
    }
    else if ship:partsnamed("Starship.Suborbital.Pad"):length > 0 {
        set LaunchStand to ship:partsnamed("Starship.Suborbital.Pad")[0].
        set TowerHeadingVector to -facing:topvector.
        set LaunchDock to true.
    }
    else if ship:partsnamed("Starship.SQR3"):length > 0 {
        set LaunchStand to ship:partsnamed("Starship.SQR3")[0].
        set LaunchDock to true.
    }
    for x in range(0, LaunchStand:modules:length) {
        if LaunchStand:getmodulebyindex(x):hasaction("toggle fueling") or LaunchStand:getmodulebyindex(x):name:contains("ModuleGenerator") {
            set FuelingModuleNr to x.
            break.
        }
    }
    set LaunchStandMass to LaunchStand:mass.
    if OnOrbitalMount and not PadB set LaunchStandMass to LaunchStandMass + OLM:Mass + TowerBase:mass + TowerCore:mass + Mechazilla:mass.
    else if OnOrbitalMount set LaunchStandMass to LaunchStandMass + OLM:Mass + TowerCore:mass + Mechazilla:mass.
    wait 0.2.
    set tgtVec to -facing:starvector*500.
    set TowerHeadingVector to -facing:topvector.
    set descentTgtVec to -facing:topvector.
    set steeringManager:pitchpid:kd to 0.4.
    set steeringManager:yawpid:kd to 0.4.
    hudtext("High Altitude Flight Test starting..",5,2,22,yellow,false).
    set launchlabel:style:textcolor to grey.
    set message1:style:textcolor to white.
    set message2:style:textcolor to white.
    set message3:style:textcolor to white.
    set landlabel:style:textcolor to grey.
    set textbox:style:bg to "starship_img/starship_main_square_bg".
    set message1:text to "High Altitude Flight Test".
    set message2:text to "Venting in Progress".
    set message3:text to "Active Engines: " + SLactive.
    if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
    if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
    if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
    
    if ship:partsnamed("SLE.SS.OLM"):length > 0 {
        set tgtVec to v(0,0,0).
        if ship:PARTSNAMED("SLE.SS.OLIT.MZ"):length > 0 and ship:PARTSTITLED("Starship Orbital Launch Integration Tower Base"):length > 0  {
            set TowerHeadingVector to vxcl(ship:up:vector, ship:PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - ship:PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
            sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,0,1,117.5,true").
        }
        else {
            set TowerHeadingVector to vCrs(ship:up:vector, ship:north:vector).
            set tgtVec to facing:topvector*100-facing:starvector*300.
            hudtext("Tower is missing some parts !!! Landing somewhere else",10,2,18,red,true).
        }
    }
    else {
        list targets in OLMSearch.
        for tgt in OLMSearch {
            if tgt:name:contains("OrbitalLaunchMount") {
                if vessel(tgt:name):distance < HAFTAp/2 set tgtVec to (tgt:position - ship:position).
                if not vessel(tgt:name):loaded {
                    set vessel(tgt:name):loaddistance:prelaunch:load to vessel(tgt:name):distance * 1.1.
                    set vessel(tgt:name):loaddistance:landed:load to vessel(tgt:name):distance * 1.1.
                    set vessel(tgt:name):loaddistance:prelaunch:unpack to vessel(tgt:name):distance * 1.1.
                    set vessel(tgt:name):loaddistance:landed:unpack to vessel(tgt:name):distance * 1.1.
                }
                when vessel(tgt:name):loaded then {
                    if Vessel(tgt:name):PARTSNAMED("SLE.SS.OLIT.MZ"):length > 0 and Vessel(tgt:name):PARTSTITLED("Starship Orbital Launch Integration Tower Base"):length > 0  
                        set TowerHeadingVector to vxcl(Vessel(tgt:name):up:vector, Vessel(tgt:name):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Vessel(tgt:name):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
                    else {
                        set TowerHeadingVector to vCrs(Vessel(tgt:name):up:vector, Vessel(tgt:name):north:vector).
                        hudtext("Tower is missing some parts !!! Landing somewhere else",10,2,18,red,true).
                    }
                    set vessel(tgt:name):loaddistance:prelaunch:load to 2400.
                    set vessel(tgt:name):loaddistance:landed:load to 2400.
                    set vessel(tgt:name):loaddistance:prelaunch:unpack to 2200.
                    set vessel(tgt:name):loaddistance:landed:unpack to 2200.
                    set vessel(tgt:name):loaddistance:prelaunch:unload to 4200.
                    set vessel(tgt:name):loaddistance:landed:unload to 4200.
                    set vessel(tgt:name):loaddistance:prelaunch:pack to 4000.
                    set vessel(tgt:name):loaddistance:landed:pack to 4000.
                }
            }
        }
    }
    wait 0.
    set landingzone to ship:body:geopositionof(tgtVec).
    wait 0.
    addons:tr:settarget(landingzone).
    set tgtVec to tgtVec - TowerHeadingVector:normalized * 4800.
    if tgtVec:mag > HAFTAp/1.6 {
        set tgtVec to -facing:starvector*500 - TowerHeadingVector:normalized * 4800.
        hudtext("Landing Target too far away..Landing somewhere closer",5,2,20,red,false).
    }
    set Venting to false. set Fueling to true.
    if SLEThrust*3*0.9 < (ship:mass-LaunchStandMass)*9.81*1.19 {
        set Venting to true.
        sCMNTank:activate.
    }
    else if SLEThrust*3*0.9 > (ship:mass-LaunchStandMass)*9.81*1.24 {
        set Fueling to true.
        if LaunchStand:getmodulebyindex(FuelingModuleNr):HasEvent("Start Fueling") {
            LaunchStand:getmodulebyindex(FuelingModuleNr):DoEvent("Start Fueling").
        }
    }
    set Fam1 to 90*Scale.
    set Fam2 to 80*Scale.
    when SLEThrust*3*0.9 > (ship:mass-LaunchStandMass)*9.81*1.19 and SLEThrust*3*0.9 < (ship:mass-LaunchStandMass)*9.81*1.24 then {
        if LaunchStand:getmodulebyindex(FuelingModuleNr):HasEvent("Stop Fueling") {
            LaunchStand:getmodulebyindex(FuelingModuleNr):DoEvent("Stop Fueling").
        }
        sCMNTank:activate.
        set TimeStamp1 to time:seconds.
        for HAFTres1 in Tank:resources {if HAFTres1:name:contains("Ox") {set Fam1 to HAFTres1:amount. set Fcap to HAFTres1:capacity.}}
        when time:seconds - TimeStamp1 > 1 then {
            for HAFTres2 in Tank:resources {if HAFTres2:name:contains("Ox") set Fam2 to HAFTres2:amount.}
            set VentSpeed to (Fam1-Fam2)/(time:seconds - TimeStamp1).
            sCMNTank:shutdown.
            set VentstartTime to time:seconds + 120 - Fcap*((0.18*10000)/(Scale*HAFTAp))/max(0.01,VentSpeed).
            when time:seconds > VentstartTime then {
                sCMNTank:activate.
                when ((shipCH4 < 6/Scale or shipLOX < 6/Scale) and alt:radar > 0.98*HAFTAp) or ((shipCH4 < 14/Scale or shipLOX < 14/Scale) and Apoapsis < HAFTAp) then {
                    sCMNTank:shutdown.
                }
            }
        }
    }
    set HAFTthrPID to pidLoop(0.01,0.0001,0.01,0.33,1).
    set HAFTthrPID:setpoint to HAFTAp.
    set steeringManager:rollcontrolanglerange to 24.
    until SLEThrust*3*0.9 > (ship:mass-LaunchStandMass)*9.81*1.18 and SLEThrust*3*0.9 < (ship:mass-LaunchStandMass)*9.81*1.25 {
        if Venting set message2:text to "Venting in Progress: " + round(SLEThrust*3*0.9/((ship:mass-LaunchStandMass)*9.81*1.18), 3)*100 + "%".
        else if Fueling set message2:text to "Fueling in Progress: " + round(((ship:mass-LaunchStandMass)*9.81*1.24)/(SLEThrust*3*0.9), 3)*100 + "%".
        wait 0.2.
    }
    set message2:text to "Countdown..".
    set missionTimer to time:seconds+10.
    wait 10.
    set message2:text to "Ascent in Progress".
    set ignTime to time:seconds.
    lock throttle to (time:seconds-ignTime)/2.
    lock steering to lookDirUp(up:vector, facing:topvector).
    for eng in SLEngines {
        eng:activate.
        set message3:text to "Active Engines: " + SLactive.
        wait 0.3.
    } 
    wait 0.5.
    if LaunchClamp LaunchStand:getmodule("LaunchClamp"):doaction("release clamp", true).
    else if LaunchDock LaunchStand:getmodule("ModuleDockingNode"):doaction("undock node", true).
    when (time:seconds-ignTime)/2 > 0.95 then lock throttle to HAFTthrPID:update(time:seconds, apoapsis)-0.1.
    when apoapsis > HAFTAp/2 then if SLEngines[0]:hassuffix("activate") {
        SLEngines[1]:shutdown.
        SLEngines[1]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
        set steeringManager:pitchpid:kd to 0.6.
        set steeringManager:yawpid:kd to 0.6.
        wait 0.
        set message3:text to "Active Engines: " + SLactive.
        lock steering to lookDirUp(up:vector*10+tgtVec*2.6/HAFTAp-0.024*vxcl(TowerHeadingVector, GSVec), -TowerHeadingVector) * angleAxis(vAng(up:vector, ship:position + facing:topvector:normalized*0.5*Scale/1.6 + up:vector:normalized*(SLEngines[0]:position - ship:position):mag),-ship:facing:starvector+facing:topvector).
    }
    when apoapsis > HAFTAp-1340 and not ShipType:contains("SN") or apoapsis > HAFTAp-1140 then
        if kuniverse:timewarp:warp > 0 set kuniverse:timewarp:warp to 0.
    when apoapsis > HAFTAp-1300 and not ShipType:contains("SN") or apoapsis > HAFTAp-1100 then if SLEngines[0]:hassuffix("activate") {
        set steeringManager:pitchpid:kd to 0.8.
        set steeringManager:yawpid:kd to 0.8.
        when verticalSpeed < 50 then if Apoapsis < HAFTAp {set HAFTthrPID:kd to 0.}
        SLEngines[2]:shutdown.
        SLEngines[2]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
        wait 0.2.
        lock throttle to HAFTthrPID:update(time:seconds, apoapsis).
        lock steering to lookDirUp(facing:forevector*10+up:vector*10+tgtVec*1.2/HAFTAp-0.0075*GSVec-0.02*vxcl(TowerHeadingVector, GSVec), -TowerHeadingVector) * angleAxis(vAng(up:vector, ship:position + facing:topvector:normalized*1*Scale/1.6 + up:vector:normalized*(SLEngines[0]:position - ship:position):mag),-ship:facing:starvector).
        wait 0.
        if tgtVec:mag < 800 
            when vAng(facing:forevector, lookDirUp(facing:forevector*10+up:vector*10+tgtVec*1.2/HAFTAp-0.0075*GSVec-0.02*vxcl(TowerHeadingVector, GSVec), -TowerHeadingVector) * angleAxis(vAng(up:vector, ship:position + facing:topvector:normalized*1*Scale/1.6 + up:vector:normalized*(SLEngines[0]:position - ship:position):mag),-ship:facing:starvector):forevector) < 1 and angularVel:mag < 0.02 then 
                lock steering to lookDirUp(facing:forevector*10+up:vector*10+tgtVec*1.2/HAFTAp-0.0175*GSVec-0.03*vxcl(TowerHeadingVector, GSVec), -TowerHeadingVector) * angleAxis(vAng(up:vector, ship:position + facing:topvector:normalized*1*Scale/1.6 + up:vector:normalized*(SLEngines[0]:position - ship:position):mag),-ship:facing:starvector).
    }
    when alt:radar > 123 then lock steering to lookDirUp(up:vector*10+tgtVec*1.2/HAFTAp, -TowerHeadingVector*0.2 + facing:topvector).
    when alt:radar > 243 then lock steering to lookDirUp(up:vector*10+tgtVec*2.3/HAFTAp, -TowerHeadingVector).
    when alt:radar > 343 then lock steering to lookDirUp(up:vector*10+tgtVec*3.4/HAFTAp, -TowerHeadingVector).
    until apoapsis > HAFTAp {
        set tgtVec to vxcl(up:vector, landingzone:position - ship:position - 2400*TowerHeadingVector:normalized).
        if kuniverse:timewarp:warp > 1 set kuniverse:timewarp:warp to 1.
        if alt:radar > 7500 and not stopRCS rcs on.
        else rcs off.
        set message3:text to "Active Engines: " + SLactive.
        wait 0.1.
    }
    set HAFTthrPID:kd to 0.08.
    set HAFTthrPID:setpoint to 5.
    set HAFTthrPID:kp to 0.2.
    set HAFTthrPID:kd to 0.04.
    lock throttle to HAFTthrPID:update(time:seconds, verticalSpeed).
    set message2:text to "Hovering..".
    until verticalSpeed < 10 {
        set tgtVec to vxcl(up:vector, landingzone:position - ship:position - 2400*TowerHeadingVector:normalized).
        if kuniverse:timewarp:warp > 0 set kuniverse:timewarp:warp to 0.
        if alt:radar > 7500 and not stopRCS rcs on.
        else rcs off.
        set message3:text to "Active Engines: " + SLactive.
        wait 0.1.
    }
    sCMNTank:activate.
    lock steering to lookDirUp(facing:forevector*6*Scale+up:vector*10-0.12*GSVec-0.12*vxcl(TowerHeadingVector, GSVec)+0.06*TowerHeadingVector+tgtVec*1.6/HAFTAp, -TowerHeadingVector) * angleAxis(vAng(up:vector, ship:position + facing:topvector:normalized*1*Scale/1.6 + up:vector:normalized*(SLEngines[0]:position - ship:position):mag),-ship:facing:starvector).
    until shipCH4 < 7/(Scale^0.7) {
        set tgtVec to vxcl(up:vector, landingzone:position - ship:position - 2400*TowerHeadingVector:normalized).
        if kuniverse:timewarp:warp > 0 set kuniverse:timewarp:warp to 0.
        if alt:radar > 7400 and not stopRCS rcs on.
        else rcs off.
        set message3:text to "Active Engines: " + SLactive.
        wait 0.1.
    }
    set descentTgtVec to vxcl(up:vector, landingzone:position - ship:position).
    sCMNTank:shutdown.
    set message2:text to "Transition to horizontal in Progress".
    setflaps(24, 85, 1, 32).
    set steeringManager:pitchpid:kd to 1.
    lock steering to lookDirUp(descentTgtVec+0.2*up:vector, up:vector).
    set stopRCS to true.
    wait 0.2.
    if SLEngines[0]:hassuffix("activate") SLEngines[2]:shutdown.
    lock throttle to 0.
    wait 0.
    set message3:text to "Active Engines: " + SLactive.
    set stopRCS to false.
    if not RSS and not ShipType:contains("SN") and not ShipType:contains("Block2") and not ShipType:contains("Block3") for res in tank:resources {
        if res:name = "Oxidizer" {
            set RepositionOxidizer to TRANSFERALL("Oxidizer", HeaderTank, Tank).
            set RepositionOxidizer:ACTIVE to TRUE.
        }
        if res:name = "LiquidFuel" {
            set RepositionLF to TRANSFERALL("LiquidFuel", HeaderTank, Tank).
            set RepositionLF:ACTIVE to TRUE.
        }
        if res:name = "LqdMethane" {
            set RepositionLF to TRANSFERALL("LqdMethane", HeaderTank, Tank).
            set RepositionLF:ACTIVE to TRUE.
        }
    } else for res in tank:resources {
        if res:name = "Oxidizer" {
            set RepositionOxidizer to TRANSFERALL("Oxidizer", Tank, HeaderTank).
            set RepositionOxidizer:ACTIVE to TRUE.
        }
        if res:name = "LiquidFuel" {
            set RepositionLF to TRANSFERALL("LiquidFuel", Tank, HeaderTank).
            set RepositionLF:ACTIVE to TRUE.
        }
        if res:name = "LqdMethane" {
            set RepositionLF to TRANSFERALL("LqdMethane", Tank, HeaderTank).
            set RepositionLF:ACTIVE to TRUE.
        }
    }
    until vAng(facing:topvector, up:vector) < 12 and verticalSpeed < 0 {
        if alt:radar > 8000 and not stopRCS rcs on.
        else rcs off.
        wait 0.1.
        set message3:text to "Active Engines: " + SLactive.
    }
    SLEngines[2]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
    SLEngines[1]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
    ReEntryAndLand().
    hudtext("High Altitude Flight Test complete..",5,2,18,green,false).
    set HAFTFinished to true.
}


SetLoadDistances(ship, "default").
lock throttle to 0.
unlock throttle.

if OnOrbitalMount {
    if RSS {
        sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaHeight,12,0.8").
        if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,1,97.5,false").
        else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,1,97.5,false").
        sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaPushers,0,0.2,1.12,false").
        sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaStabilizers,0").
    }
    else {
        sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaHeight,4,0.5").
        if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,1,97.5,false").
        else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,1,97.5,false").
        sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaPushers,0,0.2,0.7,false").
        sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaStabilizers,0").
    }
    if ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
        set OnOrbitalMount to True.
        set OLM to ship:partstitled("Starship Orbital Launch Mount")[0].
        set OLM:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
        set TowerBase to ship:partstitled("Starship Orbital Launch Integration Tower Base")[0].
        set TowerCore to ship:partstitled("Starship Orbital Launch Integration Tower Core")[0].
        //set TowerTop to ship:partstitled("Starship Orbital Launch Integration Tower Rooftop")[0].
        set SQD to ship:partstitled("Starship Quick Disconnect Arm")[0].
        set SteelPlate to ship:partstitled("Water Cooled Steel Plate")[0].
        Set Mechazilla to ship:partsnamed("SLE.SS.OLIT.MZ")[0].
        if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Extension") {
            SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Extension").
        }
    } else if ship:partsnamed("OLM.B2"):length > 0 {
        set OnOrbitalMount to True.
        set OLM to ship:partsnamed("OLM.B2")[0].
        set OLM:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
        set Mechazilla to ship:partsnamed("PadB.Chopsticks")[0].
        set TowerCore to ship:partsnamed("OLIT.2")[0].
        if ship:partsnamed("Sqd.2"):length > 0 {
            set SQD to ship:partsnamed("Sqd.2")[0].
        }
        set SteelPlate to ship:partsnamed("OLM.B2")[0].
        set PadB to true.
        if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Extension") {
            SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Extension").
        }
    }
}
set ship:type to "Ship".
ShipsInOrbit().
if not ShipType:contains("SN") and ship:partsnamed("SEP.24.SHIP.PROTO.BODY"):length < 1 and (ship:partsnamed("SEP.23.SHIP.BODY"):length > 0 or ship:partsnamed("SEP.24.SHIP.CORE"):length > 0) Tank:getmodule("ModuleDockingNode"):SETFIELD("docking acquire force", 0).
FindParts().

if ship:name:contains("OrbitalLaunchMount") {
    set ship:name to ("Starship " + ShipType).
}
if ship:partsnamedpattern("VS.25.BL2"):length > 1 {
    set ShipSubType to "Block2".
    set TRJCorrection to TRJCorrection*0.6.
}
if ShipType:contains("Block1") or ShipType:contains("Block3") {
    if RSS {
        set VentRate to VentRate * 1.3.
    }
    else set VentRate to VentRate * 1.5.
}
if ShipType:contains("Block2") {
    if RSS {
        set VentRate to VentRate * 0.7.
    }
    else set VentRate to VentRate * 0.9.
}
print ShipType.
print ShipSubType.
print "Starship Interface startup complete!".



//-------------Start Graphic User Interface-------------//



local IgnitionChancesGUI is GUI(320).
    set IgnitionChancesGUI:style:bg to "starship_img/starship_background".
    set IgnitionChancesGUI:style:border:h to 10.
    set IgnitionChancesGUI:style:border:v to 10.
    set IgnitionChancesGUI:style:padding:v to 0.
    set IgnitionChancesGUI:style:padding:h to 0.
    set IgnitionChancesGUI:x to 240.
    set IgnitionChancesGUI:y to 240.
    set IgnitionChancesGUI:skin:button:bg to "starship_img/starship_background".
    set IgnitionChancesGUI:skin:button:on:bg to "starship_img/starship_background_light".
    set IgnitionChancesGUI:skin:button:hover:bg to "starship_img/starship_background_light".
    set IgnitionChancesGUI:skin:button:hover_on:bg to "starship_img/starship_background_light".
    set IgnitionChancesGUI:skin:button:active:bg to "starship_img/starship_background_light".
    set IgnitionChancesGUI:skin:button:active_on:bg to "starship_img/starship_background_light".
    set IgnitionChancesGUI:skin:button:border:v to 10.
    set IgnitionChancesGUI:skin:button:border:h to 10.
    set IgnitionChancesGUI:skin:button:textcolor to white.
    set IgnitionChancesGUI:skin:label:textcolor to white.
local SettingsMenu is IgnitionChancesGUI:addhlayout().
local IgnChaLayout is SettingsMenu:addvlayout().
local FlightSettingsLayout is SettingsMenu:addvlayout().
local FlightSettingsLayout2 is SettingsMenu:addvlayout().
local FlightSettingsLayout3 is SettingsMenu:addvlayout().
local Quest is IgnChaLayout:addlabel().
    set Quest:text to "<b>Ignition Chances</b>".
    set Quest:style:margin:top to 14.
    set Quest:style:margin:bottom to 16.
    set Quest:style:margin:left to 12.
    set Quest:style:margin:right to 8.
    set Quest:style:fontsize to 16.

local LOQuest is IgnChaLayout:addlabel().
    set LOQuest:text to "<b>Lift-Off:</b>".
    set LOQuest:style:margin:top to 12.
    set LOQuest:style:margin:bottom to 12.
    set LOQuest:style:margin:left to 12.
local LOLayout is IgnChaLayout:addhlayout().
local LOSelect is LOLayout:addtextfield().
    set LOSelect:tooltip to " All 33".
    set LOSelect:style:width to 100.
    set LOSelect:style:margin:bottom to 14.
    set LOSelect:style:margin:left to 12.
local LOMult is LOLayout:addlabel().
    set LOMult:text to "%".
    set LOMult:style:margin:left to 6.
    set LOMult:style:margin:bottom to 12.

local HSQuest is IgnChaLayout:addlabel().
    set HSQuest:text to "<b>Ship:</b>".
    set HSQuest:style:margin:top to 12.
    set HSQuest:style:margin:bottom to 12.
    set HSQuest:style:margin:left to 12.
local HSLayout is IgnChaLayout:addhlayout().
    local HSSelect1 is HSLayout:addtextfield().
        set HSSelect1:tooltip to " Sea-Level".
        set HSSelect1:style:width to 100.
        set HSSelect1:style:margin:bottom to 12.
        set HSSelect1:style:margin:left to 12.
    local HS1Mult is HSLayout:addlabel().
        set HS1Mult:text to "%".
        set HS1Mult:style:margin:left to 6.
        set HS1Mult:style:margin:bottom to 12.
    local HSSelect2 is HSLayout:addtextfield().
        set HSSelect2:tooltip to " Vacuum".
        set HSSelect2:style:width to 100.
        set HSSelect2:style:margin:bottom to 12.
        set HSSelect2:style:margin:right to 12.
    local HS2Mult is HSLayout:addlabel().
        set HS2Mult:text to "%".
        set HS2Mult:style:margin:left to 6.
        set HS2Mult:style:margin:bottom to 12.

local BBQuest is IgnChaLayout:addlabel().
    set BBQuest:text to "<b>Boostback:</b>".
    set BBQuest:style:margin:top to 12.
    set BBQuest:style:margin:bottom to 12.
    set BBQuest:style:margin:left to 12.
local BBLayout is IgnChaLayout:addhlayout().
local BBSelect is BBLayout:addtextfield().
    set BBSelect:tooltip to " Middle Inner".
    set BBSelect:style:width to 100.
    set BBSelect:style:margin:bottom to 14.
    set BBSelect:style:margin:left to 12.
local BBMult is BBLayout:addlabel().
    set BBMult:text to "%".
    set BBMult:style:margin:left to 6.
    set BBMult:style:margin:bottom to 12.

local LBQuest is IgnChaLayout:addlabel().
    set LBQuest:text to "<b>Landing Burn (Booster):</b>".
    set LBQuest:style:margin:top to 12.
    set LBQuest:style:margin:bottom to 12.
    set LBQuest:style:margin:left to 12.
local LBLayout is IgnChaLayout:addhlayout().
    local LBSelect1 is LBLayout:addtextfield().
        set LBSelect1:tooltip to " Center".
        set LBSelect1:style:width to 100.
        set LBSelect1:style:margin:bottom to 12.
        set LBSelect1:style:margin:left to 12.
    local LB1Mult is LBLayout:addlabel().
        set LB1Mult:text to "%".
        set LB1Mult:style:margin:left to 6.
        set LB1Mult:style:margin:bottom to 12.
    local LBSelect2 is LBLayout:addtextfield().
        set LBSelect2:tooltip to " Middle Inner".
        set LBSelect2:style:width to 100.
        set LBSelect2:style:margin:bottom to 14.
        set LBSelect2:style:margin:right to 12.
    local LB2Mult is LBLayout:addlabel().
        set LB2Mult:text to "%".
        set LB2Mult:style:margin:left to 6.
        set LB2Mult:style:margin:bottom to 12.

local Quest2 is IgnChaLayout:addlabel().
    set Quest2:text to "<b>In-Flight Failure Chance</b>".
    set Quest2:style:margin:top to 12.
    set Quest2:style:margin:bottom to 16.
    set Quest2:style:margin:left to 8.
    set Quest2:style:margin:right to 8.
    set Quest2:style:fontsize to 16.

local IFQuest is IgnChaLayout:addlabel().
    set IFQuest:text to "<b>Booster: </b>(Chance < 0.2% recommended)".
    set IFQuest:style:margin:top to 12.
    set IFQuest:style:margin:bottom to 12.
    set IFQuest:style:margin:left to 12.
local IFLayout is IgnChaLayout:addhlayout().
    local IFSelect1 is IFLayout:addtextfield().
        set IFSelect1:tooltip to " Ascent".
        set IFSelect1:style:width to 100.
        set IFSelect1:style:margin:bottom to 12.
        set IFSelect1:style:margin:left to 12.
    local IF1Mult is IFLayout:addlabel().
        set IF1Mult:text to "%".
        set IF1Mult:style:margin:left to 6.
        set IF1Mult:style:margin:bottom to 12.
    local IFSelect2 is IFLayout:addtextfield().
        set IFSelect2:tooltip to " Descent".
        set IFSelect2:style:width to 100.
        set IFSelect2:style:margin:bottom to 14.
        set IFSelect2:style:margin:right to 12.
    local IF2Mult is IFLayout:addlabel().
        set IF2Mult:text to "%".
        set IF2Mult:style:margin:left to 6.
        set IF2Mult:style:margin:bottom to 12.

local ButtonsLayout is IgnChaLayout:addhlayout().
local IgnConfirm is ButtonsLayout:addbutton().
    set IgnConfirm:text to "<b><color=green>Confirm</color></b>".
    set IgnConfirm:style:margin:bottom to 8.
    set IgnConfirm:style:margin:left to 8.
    set IgnConfirm:style:margin:right to 8.
    set IgnConfirm:onclick to {
        if LOSelect:text = "" set LOSelect:text to "100".
        if HSSelect1:text = "" set HSSelect1:text to "100".
        if HSSelect2:text = "" set HSSelect2:text to "100".
        if BBSelect:text = "" set BBSelect:text to "100".
        if LBSelect1:text = "" set LBSelect1:text to "100".
        if LBSelect2:text = "" set LBSelect2:text to "100".
        if TFinstalled {
            if IFSelect1:text = "" set IFSelect1:text to "0".
            if IFSelect2:text = "" set IFSelect2:text to "0".
        } else {
            if IFSelect1:text = "" set IFSelect1:text to "0.02".
            if IFSelect2:text = "" set IFSelect2:text to "0.2".
        }
        set LOIgnCha to LOSelect:text:toscalar.
        set SLIgnCha to HSSelect1:text:toscalar.
        set VCIgnCha to HSSelect2:text:toscalar.
        set BBIgnCha to BBSelect:text:toscalar.
        set LB1IgnCha to LBSelect1:text:toscalar.
        set LB2IgnCha to LBSelect2:text:toscalar.
        set ifIgnCha to IFSelect1:text:toscalar.
        set ifIgnCha2 to IFSelect2:text:toscalar.

        if Boosterconnected sendMessage(processor(Volume("Booster")),"IgnChance,"+BBIgnCha:tostring+","+LB1IgnCha:tostring+","+LB2IgnCha:tostring+","+ifIgnCha2:tostring).

        set IgnitionChances:pressed to false.
        IgnitionChancesGUI:hide().
    }.

local IgnSave is ButtonsLayout:addbutton().
    set IgnSave:text to "<b><color=green>Save & Confirm</color></b>".
    set IgnSave:style:margin:bottom to 8.
    set IgnSave:style:margin:left to 8.
    set IgnSave:style:margin:right to 8.
    set IgnSave:onclick to {
        if LOSelect:text = "" set LOSelect:text to "100".
        if HSSelect1:text = "" set HSSelect1:text to "100".
        if HSSelect2:text = "" set HSSelect2:text to "100".
        if BBSelect:text = "" set BBSelect:text to "100".
        if LBSelect1:text = "" set LBSelect1:text to "100".
        if LBSelect2:text = "" set LBSelect2:text to "100".
        if TFinstalled {
            if IFSelect1:text = "" set IFSelect1:text to "0".
            if IFSelect2:text = "" set IFSelect2:text to "0".
        } else {
            if IFSelect1:text = "" set IFSelect1:text to "0.02".
            if IFSelect2:text = "" set IFSelect2:text to "0.2".
        }
        set LOIgnCha to LOSelect:text:toscalar.
        set SLIgnCha to HSSelect1:text:toscalar.
        set VCIgnCha to HSSelect2:text:toscalar.
        set BBIgnCha to BBSelect:text:toscalar.
        set LB1IgnCha to LBSelect1:text:toscalar.
        set LB2IgnCha to LBSelect2:text:toscalar.
        set ifIgnCha to IFSelect1:text:toscalar.
        set ifIgnCha2 to IFSelect2:text:toscalar.

        SaveToSettings("IgnChances1",LOIgnCha).
        SaveToSettings("IgnChances2",SLIgnCha).
        SaveToSettings("IgnChances3",VCIgnCha).
        SaveToSettings("IgnChances4",BBIgnCha).
        SaveToSettings("IgnChances5",LB1IgnCha).
        SaveToSettings("IgnChances6",LB2IgnCha).
        SaveToSettings("IgnChances7",ifIgnCha).
        SaveToSettings("IgnChances8",ifIgnCha2).

        if Boosterconnected sendMessage(processor(Volume("Booster")),"IgnChance,"+BBIgnCha:tostring+","+LB1IgnCha:tostring+","+LB2IgnCha:tostring+","+ifIgnCha2:tostring).

        set IgnitionChances:pressed to false.
        IgnitionChancesGUI:hide().
    }.


local FlightSettingsHeader is FlightSettingsLayout:addlabel().
    set FlightSettingsHeader:text to "<b>(Pre-)Flight Settings</b>".
    set FlightSettingsHeader:style:margin:top to 14.
    set FlightSettingsHeader:style:margin:bottom to 16.
    set FlightSettingsHeader:style:margin:left to 24.
    set FlightSettingsHeader:style:margin:right to 16.
    set FlightSettingsHeader:style:fontsize to 16.

local HideInterfaceSetting is FlightSettingsLayout:addbutton(" Hide Interface during Flight Operations").
    set HideInterfaceSetting:style:fontsize to 16.
    set HideInterfaceSetting:style:margin:left to 24.
    set HideInterfaceSetting:style:margin:top to 24.
    set HideInterfaceSetting:style:margin:right to 16.
    set HideInterfaceSetting:style:height to 24.
local HISettingLabel is FlightSettingsLayout:addlabel().
    set HISettingLabel:style:fontsize to 12.
    set HISettingLabel:style:margin:left to 24.
    set HISettingLabel:style:margin:top to 5.
    set HISettingLabel:style:margin:right to 8.
    set HISettingLabel:style:height to 18.
    if HideGUI set HISettingLabel:text to "Currently On".
    else set HISettingLabel:text to "Currently Off".
set HideInterfaceSetting:onclick to {
    set HideGUI to not HideGUI.
    SaveToSettings("HideGUI", HideGUI).
    if HideGUI set HISettingLabel:text to "Currently On".
    else set HISettingLabel:text to "Currently Off".
}.

local ShowTelemetrySetting is FlightSettingsLayout:addbutton(" Show Telemetry").
    set ShowTelemetrySetting:style:fontsize to 16.
    set ShowTelemetrySetting:style:margin:left to 24.
    set ShowTelemetrySetting:style:margin:top to 24.
    set ShowTelemetrySetting:style:margin:right to 16.
    set ShowTelemetrySetting:style:height to 24.
local STSettingLabel is FlightSettingsLayout:addlabel().
    set STSettingLabel:style:fontsize to 12.
    set STSettingLabel:style:margin:left to 24.
    set STSettingLabel:style:margin:top to 5.
    set STSettingLabel:style:margin:right to 8.
    set STSettingLabel:style:height to 18.
    if showTelemetry set STSettingLabel:text to "Currently On".
    else set STSettingLabel:text to "Currently Off".
set ShowTelemetrySetting:onclick to {
    set showTelemetry to not showTelemetry.
    SaveToSettings("showTelemetry", showTelemetry).
    if showTelemetry {
        set STSettingLabel:text to "Currently On".
        if Boosterconnected sendMessage(processor(Volume("Booster")),"showTelemetry,"+showTelemetry).
        sTelemetry:show().
    }
    else {
        set STSettingLabel:text to "Currently Off".
        if Boosterconnected sendMessage(processor(Volume("Booster")),"showTelemetry,"+showTelemetry).
        sTelemetry:hide().
    }
}.

local AutoMode is FlightSettingsLayout:addbutton(" Automatic Mode").
    set AutoMode:style:fontsize to 16.
    set AutoMode:style:margin:left to 24.
    set AutoMode:style:margin:top to 24.
    set AutoMode:style:margin:right to 16.
    set AutoMode:style:height to 24.
local AutoModeTooltip is FlightSettingsLayout:addlabel().
    set AutoModeTooltip:style:fontsize to 10.
    set AutoModeTooltip:style:margin:left to 24.
    set AutoModeTooltip:style:margin:top to 5.
    set AutoModeTooltip:style:margin:right to 8.
    set AutoModeTooltip:style:height to 18.
    set AutoModeTooltip:text to "Removes more UI (Catch Decision with AG9 and AG10)".
local AutoModeLabel is FlightSettingsLayout:addlabel().
    set AutoModeLabel:style:fontsize to 12.
    set AutoModeLabel:style:margin:left to 24.
    set AutoModeLabel:style:margin:top to 5.
    set AutoModeLabel:style:margin:right to 8.
    set AutoModeLabel:style:height to 18.
    if fullAuto set AutoModeLabel:text to "Currently On".
    else set AutoModeLabel:text to "Currently Off".
set lastChangeTimer to time:seconds.
set AutoMode:onclick to {
    set fullAuto to not fullAuto.
    SaveToSettings("fullAuto", fullAuto).
    if Boosterconnected sendMessage(processor(Volume("Booster")),"fullAuto,"+fullAuto).
    if fullAuto set AutoModeLabel:text to "Currently On".
    else set AutoModeLabel:text to "Currently Off".
}.


local SBTOSetting is FlightSettingsLayout:addbutton(" Single Burn To Orbit").
    set SBTOSetting:style:fontsize to 16.
    set SBTOSetting:style:margin:left to 24.
    set SBTOSetting:style:margin:top to 24.
    set SBTOSetting:style:margin:right to 16.
    set SBTOSetting:style:height to 24.
local SBTOSettingLabel is FlightSettingsLayout:addlabel().
    set SBTOSettingLabel:style:fontsize to 12.
    set SBTOSettingLabel:style:margin:left to 24.
    set SBTOSettingLabel:style:margin:top to 5.
    set SBTOSettingLabel:style:margin:right to 8.
    set SBTOSettingLabel:style:height to 18.
    if SBTO set SBTOSettingLabel:text to "Currently On".
    else set SBTOSettingLabel:text to "Currently Off".
set SBTOSetting:onclick to {
    set SBTO to not SBTO.
    SaveToSettings("SBTO", SBTO).
    if SBTO set SBTOSettingLabel:text to "Currently On".
    else set SBTOSettingLabel:text to "Currently Off".
}.

local MissionNamer is FlightSettingsLayout:addtextfield().
    set MissionNamer:style:fontsize to 16.
    set MissionNamer:style:margin:left to 24.
    set MissionNamer:style:margin:top to 24.
    set MissionNamer:style:margin:right to 8.
    set MissionNamer:style:height to 24.
    set MissionNamer:tooltip to "Enter Mission Name".
local MissionNameSetter is FlightSettingsLayout:addhlayout().
local MissionNameSet is MissionNameSetter:addbutton("Set Name").
    set MissionNameSet:style:fontsize to 16.
    set MissionNameSet:style:margin:left to 24.
    set MissionNameSet:style:margin:top to 8.
    set MissionNameSet:style:margin:right to 8.
    set MissionNameSet:style:height to 24.
    set MissionNameSet:style:align to "Center".
local MissionNameSave is MissionNameSetter:addbutton("Set & Save Name").
    set MissionNameSave:style:fontsize to 16.
    set MissionNameSave:style:margin:left to 6.
    set MissionNameSave:style:margin:top to 8.
    set MissionNameSave:style:margin:right to 16.
    set MissionNameSave:style:height to 24.
    set MissionNameSave:style:align to "Center".
set MissionNameSet:onclick to {
    set MissionName to MissionNamer:text.
    set ClockHeader:text to MissionName.
    if Boosterconnected sendMessage(processor(Volume("Booster")),"MissionName,"+MissionName).
}.
set MissionNameSave:onclick to {
    set MissionName to MissionNamer:text.
    set ClockHeader:text to MissionName.
    if Boosterconnected sendMessage(processor(Volume("Booster")),"MissionName,"+MissionName).
    SaveToSettings("MissionName", MissionName).
}.

local MissionCountdown is FlightSettingsLayout:addtextfield().
    set MissionCountdown:style:fontsize to 16.
    set MissionCountdown:style:margin:left to 24.
    set MissionCountdown:style:margin:top to 24.
    set MissionCountdown:style:margin:right to 8.
    set MissionCountdown:style:height to 24.
    set MissionCountdown:tooltip to "Enter Countdown Start (default: '17')".
local MissionCountdownSetter is FlightSettingsLayout:addhlayout().
local MissionCountdownSet is MissionCountdownSetter:addbutton("Set").
    set MissionCountdownSet:style:fontsize to 16.
    set MissionCountdownSet:style:margin:left to 24.
    set MissionCountdownSet:style:margin:top to 8.
    set MissionCountdownSet:style:margin:right to 8.
    set MissionCountdownSet:style:height to 24.
    set MissionCountdownSet:style:align to "Center".
local MissionCountdownSave is MissionCountdownSetter:addbutton("Set & Save").
    set MissionCountdownSave:style:fontsize to 16.
    set MissionCountdownSave:style:margin:left to 6.
    set MissionCountdownSave:style:margin:top to 8.
    set MissionCountdownSave:style:margin:right to 16.
    set MissionCountdownSave:style:height to 24.
    set MissionCountdownSave:style:align to "Center".
set MissionCountdownSet:onclick to {
    if MissionCountdown:text = "" set MissionCountdown:text to "17".
    set TMinusCountdown to MissionCountdown:text:toscalar.
    if TMinusCountdown < 17 set TMinusCountdown to 17.
    if Boosterconnected sendMessage(processor(Volume("Booster")),"TMinusCountdown,"+TMinusCountdown).
    if OnOrbitalMount sendMessage(processor(Volume("OrbitalLaunchMount")),"TMinusCountdown,"+TMinusCountdown).
}.
set MissionCountdownSave:onclick to {
    if MissionCountdown:text = "" set MissionCountdown:text to "17".
    set TMinusCountdown to MissionCountdown:text:toscalar.
    if TMinusCountdown < 17 set TMinusCountdown to 17.
    if Boosterconnected sendMessage(processor(Volume("Booster")),"TMinusCountdown,"+TMinusCountdown).
    if OnOrbitalMount sendMessage(processor(Volume("OrbitalLaunchMount")),"TMinusCountdown,"+TMinusCountdown).
    SaveToSettings("TMinusCountdown", TMinusCountdown).
}.

local FlSetLaySpace is FlightSettingsLayout2:addlabel("").
    set FlSetLaySpace:style:height to 36.

local bHighSplash is FlightSettingsLayout2:addbutton(" High Booster Splashdown").
    set bHighSplash:style:fontsize to 16.
    set bHighSplash:style:margin:left to 24.
    set bHighSplash:style:margin:top to 24.
    set bHighSplash:style:margin:right to 16.
    set bHighSplash:style:height to 24.
local bHighSplashLabel is FlightSettingsLayout2:addlabel().
    set bHighSplashLabel:style:fontsize to 12.
    set bHighSplashLabel:style:margin:left to 24.
    set bHighSplashLabel:style:margin:top to 5.
    set bHighSplashLabel:style:margin:right to 8.
    set bHighSplashLabel:style:height to 18.
    if bHighSplashBool set bHighSplashLabel:text to "Currently On".
    else set bHighSplashLabel:text to "Currently Off".
set bHighSplash:onclick to {
    set bHighSplashBool to not bHighSplashBool.
    SaveToSettings("highSplash", bHighSplashBool).
    if Boosterconnected sendMessage(processor(Volume("Booster")),"highSplash,"+bHighSplashBool).
    if bHighSplashBool set bHighSplashLabel:text to "Currently On".
    else set bHighSplashLabel:text to "Currently Off".
}.

local bBl3LandingProf is FlightSettingsLayout2:addbutton(" Booster Landing Burn 13>5>3").
    set bBl3LandingProf:style:fontsize to 16.
    set bBl3LandingProf:style:margin:left to 24.
    set bBl3LandingProf:style:margin:top to 24.
    set bBl3LandingProf:style:margin:right to 16.
    set bBl3LandingProf:style:height to 24.
local bBl3LandingProfLabel is FlightSettingsLayout2:addlabel().
    set bBl3LandingProfLabel:style:fontsize to 12.
    set bBl3LandingProfLabel:style:margin:left to 24.
    set bBl3LandingProfLabel:style:margin:top to 5.
    set bBl3LandingProfLabel:style:margin:right to 8.
    set bBl3LandingProfLabel:style:height to 18.
    if Bl3LndProf set bBl3LandingProfLabel:text to "Currently On".
    else set bBl3LandingProfLabel:text to "Currently Off".
set bBl3LandingProf:onclick to {
    set Bl3LndProf to not Bl3LndProf.
    SaveToSettings("Bl3LndProf", Bl3LndProf).
    if Boosterconnected sendMessage(processor(Volume("Booster")),"Bl3LndProf,"+Bl3LndProf).
    if Bl3LndProf set bBl3LandingProfLabel:text to "Currently On".
    else set bBl3LandingProfLabel:text to "Currently Off".
}.


local FlightSettingsHeader2 is FlightSettingsLayout3:addlabel().
    set FlightSettingsHeader2:text to "<b>Automatic Programs</b>".
    set FlightSettingsHeader2:style:margin:top to 14.
    set FlightSettingsHeader2:style:margin:bottom to 16.
    set FlightSettingsHeader2:style:margin:left to 24.
    set FlightSettingsHeader2:style:margin:right to 16.
    set FlightSettingsHeader2:style:fontsize to 16.

set StaticFireFinished to false.
local sStaticFire is FlightSettingsLayout3:addbutton(" Ship Static Fire   ").
    set sStaticFire:style:fontsize to 16.
    set sStaticFire:style:margin:left to 24.
    set sStaticFire:style:margin:top to 24.
    set sStaticFire:style:margin:right to 16.
    set sStaticFire:style:height to 24.
set sStaticFire:onclick to {
    set IgnitionChances:pressed to false.
    IgnitionChancesGUI:hide().
    IgnitionChancesOpen:hide().
    when StaticFireFinished then {
        set StaticFireFinished to false.
        IgnitionChancesOpen:show().
    }
    EngineTest().
}.

set HAFTFinished to false.
local sHAFT is FlightSettingsLayout3:addbutton(" High Altitude Flight Test").
    set sHAFT:style:fontsize to 16.
    set sHAFT:style:margin:left to 24.
    set sHAFT:style:margin:top to 24.
    set sHAFT:style:margin:right to 16.
    set sHAFT:style:height to 24.
local sHAFTAp is FlightSettingsLayout3:addtextfield().
    set sHAFTAp:style:fontsize to 16.
    set sHAFTAp:style:margin:left to 24.
    set sHAFTAp:style:margin:top to 24.
    set sHAFTAp:style:margin:right to 8.
    set sHAFTAp:style:height to 24.
    set sHAFTAp:tooltip to "Enter Target Apogee [m] (default: '10000')".
set sHAFTAp:onchange to {
    parameter inputNumber.
    if inputNumber = "" set HAFTAp to 10000.
    else set HAFTAp to inputNumber:toscalar.
}.
set sHAFT:onclick to {
    set IgnitionChances:pressed to false.
    IgnitionChancesGUI:hide().
    IgnitionChancesOpen:hide().
    when HAFTFinished then {
        set HAFTFinished to false.
        IgnitionChancesOpen:show().
    }
    HighAltitudeFlightTest().
}.

set bStaticFireFinished to false.
local bStaticFire is FlightSettingsLayout3:addbutton(" Booster Static Fire    ").
    set bStaticFire:style:fontsize to 16.
    set bStaticFire:style:margin:left to 24.
    set bStaticFire:style:margin:top to 24.
    set bStaticFire:style:margin:right to 16.
    set bStaticFire:style:height to 24.
set bStaticFire:onclick to {
    set IgnitionChances:pressed to false.
    IgnitionChancesGUI:hide().
    IgnitionChancesOpen:hide().
    when bStaticFireFinished then {
        set bStaticFireFinished to false.
        IgnitionChancesOpen:show().
    }
    until core:messages:empty {core:messages:pop.}
    when not core:messages:empty then {
        SET RECEIVED TO CORE:MESSAGES:POP.
        if RECEIVED:content = "bStaticFireFinished" set bStaticFireFinished to true.
        else return true.
    }
    sendMessage(processor(Volume("Booster")),"StaticFire").
}.

set IgnitionChances:ontoggle to {
    parameter toggle.
    if toggle {
        if exists("0:/settings.json") {
            set L to readjson("0:/settings.json").
            if L:haskey("IgnChances1") {
                set LOIgnCha to L["IgnChances1"].
                set LOSelect:text to LOIgnCha:tostring.
                set SLIgnCha to L["IgnChances2"].
                set HSSelect1:text to SLIgnCha:tostring.
                set VCIgnCha to L["IgnChances3"].
                set HSSelect2:text to VCIgnCha:tostring.
                set BBIgnCha to L["IgnChances4"].
                set BBSelect:text to BBIgnCha:tostring.
                set LB1IgnCha to L["IgnChances5"].
                set LBSelect1:text to LB1IgnCha:tostring.
                set LB2IgnCha to L["IgnChances6"].
                set LBSelect2:text to LB2IgnCha:tostring.
                set ifIgnCha to L["IgnChances7"].
                set IFSelect1:text to ifIgnCha:tostring.
                set ifIgnCha2 to L["IgnChances8"].
                set IFSelect2:text to ifIgnCha2:tostring.
            }
        } 
        IgnitionChancesGUI:show().
    }
    else IgnitionChancesGUI:hide().
}.


IgnitionChancesOpen:show().





local ScaleUI is GUI(300).
    set ScaleUI:style:bg to "starship_img/starship_background".
    set ScaleUI:style:border:h to 10.
    set ScaleUI:style:border:v to 10.
    set ScaleUI:style:padding:v to 0.
    set ScaleUI:style:padding:h to 0.
    set ScaleUI:x to 240.
    set ScaleUI:y to 240.
    set ScaleUI:skin:button:bg to "starship_img/starship_background".
    set ScaleUI:skin:button:on:bg to "starship_img/starship_background_light".
    set ScaleUI:skin:button:hover:bg to "starship_img/starship_background_light".
    set ScaleUI:skin:button:hover_on:bg to "starship_img/starship_background_light".
    set ScaleUI:skin:button:active:bg to "starship_img/starship_background_light".
    set ScaleUI:skin:button:active_on:bg to "starship_img/starship_background_light".
    set ScaleUI:skin:button:border:v to 10.
    set ScaleUI:skin:button:border:h to 10.
    set ScaleUI:skin:button:textcolor to white.
    set ScaleUI:skin:label:textcolor to white.
local ScaleLayout is ScaleUI:addvlayout().
local ScaleQuest is ScaleLayout:addlabel().
    set ScaleQuest:text to "Enter your Horizontal & Vertical Resolution:".
    set ScaleQuest:style:margin:top to 12.
    set ScaleQuest:style:margin:bottom to 6.
    set ScaleQuest:style:margin:left to 12.
    set ScaleQuest:style:fontsize to 18.
local ScaleQuestTT is ScaleLayout:addlabel().
    set ScaleQuestTT:text to "(f.e. '1920' and '1080' for 1080p-16:9)".
    set ScaleQuestTT:style:margin:top to 6.
    set ScaleQuestTT:style:margin:bottom to 6.
    set ScaleQuestTT:style:margin:left to 12.
    set ScaleQuestTT:style:fontsize to 12.
local ScaleSelectH is ScaleLayout:addtextfield().
    set ScaleSelectH:tooltip to "Horizontal Resolution".
    set ScaleSelectH:style:margin:bottom to 12.
    set ScaleSelectH:style:margin:left to 12.
local ScaleSelectV is ScaleLayout:addtextfield().
    set ScaleSelectV:tooltip to "Vertical Resolution".
    set ScaleSelectV:style:margin:bottom to 12.
    set ScaleSelectV:style:margin:left to 12.
local ScaleConfirm is ScaleLayout:addbutton().
    set ScaleConfirm:text to "<b><color=green>Confirm</color></b>".
    set ScaleConfirm:onclick to {
        sTelemetry:hide().
        if ScaleSelectH:text = "" or ScaleSelectV:text = "" {
            set ScaleQuestTT:text to "Please enter both resolutions!".
            ScaleConfirm:hide().
            wait 3.
            ScaleConfirm:show().
            set ScaleQuestTT:text to "(f.e. '1920' and '1080' for 1080p-16:9)".
        }
        else {
            set Resol to list(1920,1080).
            set Resol[0] to ScaleSelectH:text:tonumber(-99).
            set Resol[1] to ScaleSelectV:text:tonumber(-99).
            if Resol[0] = -99 or Resol[1] = -99 {
                set ScaleQuestTT:text to "Please enter Numbers only for both resolutions!".
                ScaleConfirm:hide().
                wait 3.
                ScaleConfirm:show().
                set ScaleQuestTT:text to "(f.e. '1920' and '1080' for 1080p-16:9)".
            }
            else {
                set ScreenRatio to Resol[0]/Resol[1].
                if ScreenRatio > 16/9 {
                    set setResol to Resol[1].
                    set ScaleResol to 1080.
                }
                else {
                    set setResol to Resol[0].
                    set ScaleResol to 1920.
                }
                set TScale to round(setResol/ScaleResol,12).
                set ScreenRatioH to ScreenRatio*(9/16).
                CreateTelemetry().
                if Boosterconnected {
                    sendMessage(processor(Volume("Booster")),"ScaleT,"+TScale:tostring).
                    set sTelemetry:style:bg to "".
                }
                SaveToSettings("TelemetryScale",TScale).
                wait 0.2.
                reboot.
                if showTelemetry sTelemetry:show().
            }
        }
        set scalebutton:pressed to false.
        ScaleUI:hide().
    }.
    





local g is GUI(600).
    set g:style:bg to "starship_img/starship_background".
    set g:style:border:h to 10.
    set g:style:border:v to 10.
    set g:style:padding:v to 0.
    set g:style:padding:h to 0.
    set g:x to -130.
    SetInterfaceLocation().

set sSpeed:onclick to {
    g:hide().
    wait 0.
    g:show().
}.

//-------------------------Skin-------------------------//


set g:skin:popupwindow:normal:bg to "starship_img/starship_background".
set g:skin:popupwindow:on:bg to "starship_img/starship_background".
set g:skin:popupwindow:hover:bg to "starship_img/starship_background".
set g:skin:popupwindow:hover_on:bg to "starship_img/starship_background".
set g:skin:popupwindow:active:bg to "starship_img/starship_background".
set g:skin:popupwindow:active_on:bg to "starship_img/starship_background".
set g:skin:popupwindow:focused:bg to "starship_img/starship_background".
set g:skin:popupwindow:focused_on:bg to "starship_img/starship_background".
set g:skin:popupwindow:border:v to 10.
set g:skin:popupwindow:border:h to 10.
set g:skin:popupwindow:margin:v to 0.
set g:skin:popupwindow:margin:h to 0.
set g:skin:popupwindow:padding:v to 0.
set g:skin:popupwindow:padding:h to 0.
set g:skin:popupwindow:height to 150.
set g:skin:popupmenuitem:fontsize to 18.


set g:skin:button:bg to "starship_img/starship_background".
set g:skin:button:on:bg to "starship_img/starship_background_light".
set g:skin:button:hover:bg to "starship_img/starship_background_light".
set g:skin:button:hover_on:bg to "starship_img/starship_background_light".
set g:skin:button:active:bg to "starship_img/starship_background_light".
set g:skin:button:active_on:bg to "starship_img/starship_background_light".
set g:skin:button:border:v to 10.
set g:skin:button:border:h to 10.
set g:skin:button:textcolor to white.

set g:skin:textfield:textcolor to white.
set g:skin:textfield:bg to "starship_img/starship_background".
set g:skin:textfield:on:bg to "starship_img/starship_background_light".
set g:skin:textfield:hover:bg to "starship_img/starship_background_light".
set g:skin:textfield:hover_on:bg to "starship_img/starship_background_light".
set g:skin:textfield:active:bg to "starship_img/starship_background_light".
set g:skin:textfield:active_on:bg to "starship_img/starship_background_light".
set g:skin:textfield:focused:bg to "starship_img/starship_background_light".
set g:skin:textfield:focused_on:bg to "starship_img/starship_background_light".
set g:skin:textfield:border:v to 10.
set g:skin:textfield:border:h to 10.
set g:skin:textfield:fontsize to 19.

set g:skin:toggle:fontsize to 15.
set g:skin:toggle:wordwrap to false.
set g:skin:toggle:bg to "starship_img/starship_radiobutton".
set g:skin:toggle:on:bg to "starship_img/starship_radiobutton_on".
set g:skin:toggle:hover:bg to "starship_img/starship_radiobutton_hover".
set g:skin:toggle:hover_on:bg to "starship_img/starship_radiobutton_on".
set g:skin:toggle:active:bg to "starship_img/starship_radiobutton_on".
set g:skin:toggle:active_on:bg to "starship_img/starship_radiobutton_on".
set g:skin:toggle:border:left to 0.
set g:skin:toggle:border:top to 0.
set g:skin:toggle:border:right to 0.
set g:skin:toggle:border:bottom to 0.

set g:skin:label:textcolor to white.


//---------------Add Buttons and Functions--------------//


local box_all is g:addvlayout().

local topbuttonbar is box_all:addhlayout().
local launchlabel to topbuttonbar:addlabel("<size=16><b>LAUNCH</b></size>").
    set launchlabel:style:width to 80.
    set launchlabel:style:height to 35.
    set launchlabel:style:border:v to 10.
    set launchlabel:style:border:h to 10.
    set launchlabel:style:align to "CENTER".
    set launchlabel:style:bg to "starship_img/starship_background_dark".
    set launchlabel:tooltip to "Launch Button Inhibited".
    launchlabel:hide().
local launchbutton to topbuttonbar:addbutton("<size=16>LAUNCH</size>").
    set launchbutton:toggle to true.
    set launchbutton:style:width to 80.
    set launchbutton:style:height to 35.
    set launchbutton:tooltip to "Prepare the Ship for Launch (with the option to cancel)".
local landlabel to topbuttonbar:addlabel("<size=16><b>DE-ORBIT & LAND</b></size>").
    set landlabel:style:width to 155.
    set landlabel:style:height to 35.
    set landlabel:style:border:v to 10.
    set landlabel:style:border:h to 10.
    set landlabel:style:align to "CENTER".
    set landlabel:style:bg to "starship_img/starship_background_dark".
    set landlabel:tooltip to "De-orbit Button Inhibited".
    landlabel:hide().
local landbutton to topbuttonbar:addbutton("<size=16>DE-ORBIT & LAND</size>").
    set landbutton:toggle to true.
    set landbutton:style:width to 155.
    set landbutton:style:height to 35.
    set landbutton:tooltip to "Prepare the Ship for Re-Entry and Landing (with the option to cancel)".
local statuslabel to topbuttonbar:addlabel("").
    set statuslabel:style:height to 35.
    set statuslabel:style:fontsize to 16.
    set statuslabel:style:align to "center".
    set statuslabel:style:vstretch to true.
    set statuslabel:style:hstretch to true.
local scalebutton is topbuttonbar:addbutton().
    set scalebutton:toggle to true.
    set scalebutton:style:width to 35.
    set scalebutton:style:height to 35.
    set scalebutton:style:bg to "starship_img/telemetryScale".
    set scalebutton:style:on:bg to "starship_img/telemetryScale_on".
    set scalebutton:style:hover:bg to "starship_img/telemetryScale_hover".
    set scalebutton:style:hover_on:bg to "starship_img/telemetryScale_on".
    set scalebutton:style:active:bg to "starship_img/telemetryScale_hover".
    set scalebutton:style:active_on:bg to "starship_img/telemetryScale_hover".
    set scalebutton:style:border:v to 0.
    set scalebutton:style:border:h to 0.
    set scalebutton:tooltip to "Scale Settings for the Telemetry".
local statusbutton is topbuttonbar:addbutton().
    set statusbutton:toggle to true.
    set statusbutton:style:width to 35.
    set statusbutton:style:height to 35.
    set statusbutton:style:bg to "starship_img/starship_status".
    set statusbutton:style:on:bg to "starship_img/starship_status_on".
    set statusbutton:style:hover:bg to "starship_img/starship_status_hover".
    set statusbutton:style:hover_on:bg to "starship_img/starship_status_on".
    set statusbutton:style:active:bg to "starship_img/starship_status_hover".
    set statusbutton:style:active_on:bg to "starship_img/starship_status_hover".
    set statusbutton:style:border:v to 0.
    set statusbutton:style:border:h to 0.
    set statusbutton:tooltip to "Status Page".
local crewbutton is topbuttonbar:addbutton().
    set crewbutton:toggle to true.
    set crewbutton:style:width to 35.
    set crewbutton:style:height to 35.
    set crewbutton:style:bg to "starship_img/starship_crew_icon".
    set crewbutton:style:on:bg to "starship_img/starship_crew_icon_on".
    set crewbutton:style:hover:bg to "starship_img/starship_crew_icon_hover".
    set crewbutton:style:hover_on:bg to "starship_img/starship_crew_icon_on".
    set crewbutton:style:active:bg to "starship_img/starship_crew_icon_hover".
    set crewbutton:style:active_on:bg to "starship_img/starship_crew_icon_hover".
    set crewbutton:style:border:v to 0.
    set crewbutton:style:border:h to 0.
    set crewbutton:tooltip to "Crew Page".
crewbutton:hide().
local orbitbutton is topbuttonbar:addbutton().
    set orbitbutton:toggle to true.
    set orbitbutton:style:width to 35.
    set orbitbutton:style:height to 35.
    set orbitbutton:style:bg to "starship_img/starship_orbit".
    set orbitbutton:style:on:bg to "starship_img/starship_orbit_on".
    set orbitbutton:style:hover:bg to "starship_img/starship_orbit_hover".
    set orbitbutton:style:hover_on:bg to "starship_img/starship_orbit_on".
    set orbitbutton:style:active:bg to "starship_img/starship_orbit_hover".
    set orbitbutton:style:active_on:bg to "starship_img/starship_orbit_hover".
    set orbitbutton:style:border:v to 0.
    set orbitbutton:style:border:h to 0.
    set orbitbutton:tooltip to "Orbit Page".
local maneuverbutton is topbuttonbar:addbutton().
    set maneuverbutton:toggle to true.
    set maneuverbutton:style:width to 35.
    set maneuverbutton:style:height to 35.
    set maneuverbutton:style:bg to "starship_img/starship_maneuver_icon".
    set maneuverbutton:style:on:bg to "starship_img/starship_maneuver_icon_on".
    set maneuverbutton:style:hover:bg to "starship_img/starship_maneuver_icon_hover".
    set maneuverbutton:style:hover_on:bg to "starship_img/starship_maneuver_icon_on".
    set maneuverbutton:style:active:bg to "starship_img/starship_maneuver_icon_hover".
    set maneuverbutton:style:active_on:bg to "starship_img/starship_maneuver_icon_hover".
    set maneuverbutton:style:border:v to 0.
    set maneuverbutton:style:border:h to 0.
    set maneuverbutton:tooltip to "Maneuver Page".
maneuverbutton:hide().
local enginebutton is topbuttonbar:addbutton().
    set enginebutton:toggle to true.
    set enginebutton:style:width to 35.
    set enginebutton:style:height to 35.
    set enginebutton:style:bg to "starship_img/starship_engine".
    set enginebutton:style:on:bg to "starship_img/starship_engine_on".
    set enginebutton:style:hover:bg to "starship_img/starship_engine_hover".
    set enginebutton:style:hover_on:bg to "starship_img/starship_engine_on".
    set enginebutton:style:active:bg to "starship_img/starship_engine_hover".
    set enginebutton:style:active_on:bg to "starship_img/starship_engine_hover".
    set enginebutton:style:border:v to 0.
    set enginebutton:style:border:h to 0.
    set enginebutton:tooltip to "Engines Page".
local attitudebutton is topbuttonbar:addbutton().
    set attitudebutton:toggle to true.
    set attitudebutton:style:width to 35.
    set attitudebutton:style:height to 35.
    set attitudebutton:style:bg to "starship_img/starship_attitude".
    set attitudebutton:style:on:bg to "starship_img/starship_attitude_on".
    set attitudebutton:style:hover:bg to "starship_img/starship_attitude_hover".
    set attitudebutton:style:hover_on:bg to "starship_img/starship_attitude_on".
    set attitudebutton:style:active:bg to "starship_img/starship_attitude_hover".
    set attitudebutton:style:active_on:bg to "starship_img/starship_attitude_hover".
    set attitudebutton:style:border:v to 0.
    set attitudebutton:style:border:h to 0.
    set attitudebutton:tooltip to "Manual Re-Entry Attitude Page (Landing armed @ 10km Radar Altitude)".
local cargobutton is topbuttonbar:addbutton().
    set cargobutton:toggle to true.
    set cargobutton:style:width to 35.
    set cargobutton:style:height to 35.
    set cargobutton:style:bg to "starship_img/starship_cargo".
    set cargobutton:style:on:bg to "starship_img/starship_cargo_on".
    set cargobutton:style:hover:bg to "starship_img/starship_cargo_hover".
    set cargobutton:style:hover_on:bg to "starship_img/starship_cargo_on".
    set cargobutton:style:active:bg to "starship_img/starship_cargo_hover".
    set cargobutton:style:active_on:bg to "starship_img/starship_cargo_hover".
    set cargobutton:style:border:v to 0.
    set cargobutton:style:border:h to 0.
    set cargobutton:tooltip to "Cargo Page".
cargobutton:hide().
local towerbutton is topbuttonbar:addbutton().
    set towerbutton:toggle to true.
    set towerbutton:style:width to 35.
    set towerbutton:style:height to 35.
    set towerbutton:style:bg to "starship_img/starship_tower".
    set towerbutton:style:on:bg to "starship_img/starship_tower_on".
    set towerbutton:style:hover:bg to "starship_img/starship_tower_hover".
    set towerbutton:style:hover_on:bg to "starship_img/starship_tower_on".
    set towerbutton:style:active:bg to "starship_img/starship_tower_hover".
    set towerbutton:style:active_on:bg to "starship_img/starship_tower_hover".
    set towerbutton:style:border:v to 0.
    set towerbutton:style:border:h to 0.
    set towerbutton:tooltip to "Tower Page".
towerbutton:hide().
local settingsbutton is topbuttonbar:addbutton().
    set settingsbutton:toggle to true.
    set settingsbutton:style:width to 35.
    set settingsbutton:style:height to 35.
    set settingsbutton:style:bg to "starship_img/starship_settings".
    set settingsbutton:style:on:bg to "starship_img/starship_settings_on".
    set settingsbutton:style:hover:bg to "starship_img/starship_settings_hover".
    set settingsbutton:style:hover_on:bg to "starship_img/starship_settings_on".
    set settingsbutton:style:active:bg to "starship_img/starship_settings_hover".
    set settingsbutton:style:active_on:bg to "starship_img/starship_settings_hover".
    set settingsbutton:style:border:v to 0.
    set settingsbutton:style:border:h to 0.
    set settingsbutton:tooltip to "Settings Page".
local g_close is topbuttonbar:addbutton("<size=20>X</size>").
    set g_close:style:textcolor to white.
    set g_close:style:bg to "starship_img/starship_blue_bg".
    set g_close:style:on:bg to "starship_img/starship_blue_bg".
    set g_close:style:hover:bg to "starship_img/starship_blue_bg".
    set g_close:style:hover_on:bg to "starship_img/starship_blue_bg".
    set g_close:style:active:bg to "starship_img/starship_blue_bg".
    set g_close:style:active_on:bg to "starship_img/starship_blue_bg".
    set g_close:style:margin:top to 6.
    set g_close:style:margin:right to 6.
    set g_close:style:width to 30.
    set g_close:tooltip to "Close the GUI and shut down the CPU? (toggle CPU power to restart)".

set g_close:onclick to {
    if not ClosingIsRunning {
        set ClosingIsRunning to true.
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        Droppriority().
        ShowHomePage().
        set message1:text to "<b><color=red>Are you sure you want to Quit?</color></b>".
        set message2:text to "<b><color=yellow>The Interface will shut down..</color></b>".
        set message3:text to "<b>Quit <color=white>or</color> Cancel?</b><color=white><size=14>  (Restart: Toggle kOS Power in Tank Section)</size></color>".
        set message3:style:textcolor to cyan.
        set cancel:text to "<b>CANCEL</b>".
        set cancel:style:textcolor to cyan.
        set execute:text to "<b>QUIT</b>".
        LogToFile("Close Button Clicked, waiting for confirm").
        if LandButtonIsRunning or LaunchButtonIsRunning or AbortLaunchInProgress {InhibitButtons(1, 0, 0).}
        else {InhibitButtons(0, 0, 0).}
        if runningprogram = "Venting Fuel.." {
            ShutDownAllEngines()..
        }
        if confirm() {
            sas on.
            lock throttle to 0.
            unlock throttle.
            if defined Nose {
                if ShipType:contains("Block1") and not ShipType:contains("EXP") {
                    HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
                }
                else {
                    Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
                }
            }
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            }
            if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
            LogToFile("Closing GUI confirmed").
            if defined watchdog {
                Watchdog:deactivate().
            }
            g:hide().
            shutdown.
        }
        else {
            LogToFile("Closing GUI Cancelled").
            set execute:text to "<b>EXECUTE</b>".
            if LandButtonIsRunning or LaunchButtonIsRunning {
                InhibitButtons(1, 1, 0).
                set message1:text to "".
                set message2:text to "".
                set message3:text to "".
                set message3:style:textcolor to white.
                if Boosterconnected {
                    set cancel:text to "<b>ABORT</b>".
                    set cancel:style:textcolor to red.
                }
                else if LaunchButtonIsRunning {
                    InhibitButtons(1, 1, 1).
                }
            }
            else {
                InhibitButtons(0, 1, 1).
                set message1:text to "".
                set message2:text to "".
                set message3:text to "".
                set message3:style:textcolor to white.
                if AttitudeIsRunning {
                    set attitudebutton:pressed to true.
                }
            }
            SetShipBGPage().
        }
        set ClosingIsRunning to false.
    }
}.

    
local mainbox is box_all:addvlayout().
local flightstack is mainbox:addstack().
local settingsstack is mainbox:addstack().
local cargostack is mainbox:addstack().
local attitudestack is mainbox:addstack().
local statusstack is mainbox:addstack().
local orbitstack is mainbox:addstack().
local enginestack is mainbox:addstack().
local crewstack is mainbox:addstack().
local towerstack is mainbox:addstack().
local maneuverstack is mainbox:addstack().
mainbox:showonly(flightstack).


set settingsbutton:ontoggle to {
    parameter toggle.
    if toggle {
        set cargobutton:pressed to false.
        set attitudebutton:pressed to false.
        set statusbutton:pressed to false.
        set orbitbutton:pressed to false.
        set enginebutton:pressed to false.
        set crewbutton:pressed to false.
        set towerbutton:pressed to false.
        set maneuverbutton:pressed to false.
        if InhibitPages = false {
            mainbox:showonly(settingsstack).
        }
        else {
            set settingsbutton:pressed to false.
        }
    }
    else {mainbox:showonly(flightstack).}
}.

set cargobutton:ontoggle to {
    parameter toggle.
    if toggle {
        set settingsbutton:pressed to false.
        set attitudebutton:pressed to false.
        set statusbutton:pressed to false.
        set orbitbutton:pressed to false.
        set enginebutton:pressed to false.
        set crewbutton:pressed to false.
        set towerbutton:pressed to false.
        set maneuverbutton:pressed to false.
        if InhibitPages = false {
            mainbox:showonly(cargostack).
        }
        else {
            set cargobutton:pressed to false.
        }
    }
    else {mainbox:showonly(flightstack).}
}.
    
set attitudebutton:ontoggle to {
    parameter toggle.
    if toggle {
        set settingsbutton:pressed to false.
        set cargobutton:pressed to false.
        set statusbutton:pressed to false.
        set orbitbutton:pressed to false.
        set enginebutton:pressed to false.
        set crewbutton:pressed to false.
        set towerbutton:pressed to false.
        set maneuverbutton:pressed to false.
        if InhibitPages = false {
            mainbox:showonly(attitudestack).
        }
        else {
            set attitudebutton:pressed to false.
        }
    }
    else {mainbox:showonly(flightstack).}
}.

set scalebutton:ontoggle to {
    parameter toggle.
    if toggle {
        set ScaleSelectH:text to "".
        set ScaleSelectV:text to "".
        ScaleUI:show().
    }
    else ScaleUI:hide().
}.


set statusbutton:ontoggle to {
    parameter toggle.
    if toggle {
        set settingsbutton:pressed to false.
        set cargobutton:pressed to false.
        set attitudebutton:pressed to false.
        set orbitbutton:pressed to false.
        set enginebutton:pressed to false.
        set crewbutton:pressed to false.
        set towerbutton:pressed to false.
        set maneuverbutton:pressed to false.
        mainbox:showonly(statusstack).
    }
    else {mainbox:showonly(flightstack).}
}.
    
set orbitbutton:ontoggle to {
    parameter toggle.
    if toggle {
        set settingsbutton:pressed to false.
        set cargobutton:pressed to false.
        set attitudebutton:pressed to false.
        set statusbutton:pressed to false.
        set enginebutton:pressed to false.
        set crewbutton:pressed to false.
        set towerbutton:pressed to false.
        set maneuverbutton:pressed to false.
        mainbox:showonly(orbitstack).
    }
    else {mainbox:showonly(flightstack).}
}.
    
set enginebutton:ontoggle to {
    parameter toggle.
    if toggle {
        set settingsbutton:pressed to false.
        set cargobutton:pressed to false.
        set attitudebutton:pressed to false.
        set statusbutton:pressed to false.
        set orbitbutton:pressed to false.
        set crewbutton:pressed to false.
        set towerbutton:pressed to false.
        set maneuverbutton:pressed to false.
        mainbox:showonly(enginestack).
    }
    else {mainbox:showonly(flightstack).}
}.

set crewbutton:ontoggle to {
    parameter toggle.
    if toggle {
        set g:style:height to 315.
        set settingsbutton:pressed to false.
        set cargobutton:pressed to false.
        set attitudebutton:pressed to false.
        set statusbutton:pressed to false.
        set enginebutton:pressed to false.
        set orbitbutton:pressed to false.
        set towerbutton:pressed to false.
        set maneuverbutton:pressed to false.
        mainbox:showonly(crewstack).
    }
    else {
        set g:style:height to 192.
        mainbox:showonly(flightstack).
    }
}.

set towerbutton:ontoggle to {
    parameter toggle.
    if toggle {
        set settingsbutton:pressed to false.
        set cargobutton:pressed to false.
        set attitudebutton:pressed to false.
        set statusbutton:pressed to false.
        set enginebutton:pressed to false.
        set orbitbutton:pressed to false.
        set crewbutton:pressed to false.
        set maneuverbutton:pressed to false.
        mainbox:showonly(towerstack).
    }
    else {mainbox:showonly(flightstack).}
}.

set maneuverbutton:ontoggle to {
    parameter toggle.
    if toggle {
        set settingsbutton:pressed to false.
        set cargobutton:pressed to false.
        set attitudebutton:pressed to false.
        set statusbutton:pressed to false.
        set enginebutton:pressed to false.
        set orbitbutton:pressed to false.
        set crewbutton:pressed to false.
        set towerbutton:pressed to false.
        mainbox:showonly(maneuverstack).
    }
    else {mainbox:showonly(flightstack).}
}.


local textbox is flightstack:addhlayout().
    SetShipBGPage().
local textboxvlayout1 is textbox:addvlayout().
    set textboxvlayout1:style:vstretch to true.
local textboxvlayout2 is textbox:addvlayout().
    set textboxvlayout2:style:bg to "starship_img/starship_main_square_bg".
    set textboxvlayout2:style:vstretch to true.
    set textboxvlayout2:style:width to 150.
local message1 is textboxvlayout1:addlabel().
    set message1:style:wordwrap to false.
    set message1:style:margin:left to 10.
    set message1:style:margin:top to 10.
    set message1:style:width to 450.
    set message1:style:fontsize to 21.
local message2 is textboxvlayout1:addlabel().
    set message2:style:wordwrap to false.
    set message2:style:margin:left to 10.
    set message2:style:width to 450.
    set message2:style:fontsize to 21.
local message3 is textboxvlayout1:addlabel().
    set message3:style:wordwrap to false.
    set message3:style:margin:left to 10.
    set message3:style:width to 450.
    set message3:style:fontsize to 21.
local message12 is textboxvlayout2:addlabel("           0  CREW").
    set message12:style:wordwrap to false.
    set message12:style:margin:top to 8.
    set message12:style:margin:left to 10.
    set message12:style:width to 30.
    set message12:style:height to 30.
    set message12:style:fontsize to 15.
    set message12:tooltip to "Number of Crew onboard / Cargo Mass".
local message22 is textboxvlayout2:addlabel("          AVNCS 0/3").
    set message22:style:wordwrap to false.
    set message22:style:margin:left to 10.
    set message22:style:width to 30.
    set message22:style:height to 30.
    set message22:style:fontsize to 15.
    set message22:style:textcolor to grey.
    set message22:style:bg to "starship_img/starship_chip".
    set message22:tooltip to "GUI requirements fulfilled / Watchdog indicator (white/grey)".
local message32 is textboxvlayout2:addlabel("          NO COM").
    set message32:style:wordwrap to false.
    set message32:style:margin:left to 10.
    set message32:style:width to 30.
    set message32:style:height to 30.
    set message32:style:fontsize to 15.
    set message32:style:textcolor to grey.
    set message32:style:bg to "starship_img/starship_signal_grey".
    set message32:tooltip to "COM1 (signal with KSC) / DLK (Downlink) or TLM (Telemetry, logging enabled)".

    

local settingsstackhlayout is settingsstack:addhlayout().
    set settingsstackhlayout:style:bg to "starship_img/starship_main_square_bg".
local settingsstackvlayout1 is settingsstackhlayout:addvlayout().
    set settingsstackvlayout1:style:vstretch to 1.
    set settingsstackvlayout1:style:margin:h to 0.
local settingsstackvlayout2 is settingsstackhlayout:addvlayout().
    set settingsstackvlayout2:style:vstretch to 1.
    set settingsstackvlayout2:style:hstretch to 1.
local settingsstackvlayout3 is settingsstackhlayout:addvlayout().

local setting1label is settingsstackvlayout1:addlabel("<b>Target Landing Zone:</b>").
    set setting1label:style:margin:left to 10.
    set setting1label:style:margin:top to 10.
    set setting1label:style:fontsize to 19.
    set setting1label:style:wordwrap to false.
    set setting1label:style:width to 225.
    set setting1label:tooltip to "Ship Landing Target coordinates (e.g. " + DefaultLaunchSite + "). Default = Launchpad".
local setting1 is settingsstackvlayout2:addtextfield(DefaultLaunchSite).
    set setting1:style:width to 175.
    set setting1:style:margin:top to 10.
local setting2 is settingsstackvlayout1:addcheckbox("<b>  Show Tooltips</b>").
    set setting2:style:margin:left to 10.
    set setting2:style:margin:top to 7.
    set setting2:style:fontsize to 18.
    set setting2:style:bg to "starship_img/starship_toggle_off".
    set setting2:style:on:bg to "starship_img/starship_toggle_on".
    set setting2:style:hover:bg to "starship_img/starship_toggle_hover".
    set setting2:style:hover_on:bg to "starship_img/starship_toggle_hover".
    set setting2:style:active:bg to "starship_img/starship_toggle_off".
    set setting2:style:active_on:bg to "starship_img/starship_toggle_on".
    set setting2:style:width to 225.
    set setting2:style:height to 29.
    set setting2:style:overflow:right to -197.
    set setting2:style:overflow:left to -3.
    set setting2:style:overflow:top to -4.
    set setting2:style:overflow:bottom to -9.
    set setting2:tooltip to "Show tooltips like this one".
local TargetLZPicker is settingsstackvlayout2:addpopupmenu().
    set TargetLZPicker:style:textcolor to white.
    set TargetLZPicker:style:fontsize to 16.
    set TargetLZPicker:style:width to 175.
    set TargetLZPicker:style:border:v to 10.
    set TargetLZPicker:style:border:h to 10.
    set TargetLZPicker:style:bg to "starship_img/starship_background".
    set TargetLZPicker:style:normal:bg to "starship_img/starship_background".
    set TargetLZPicker:style:on:bg to "starship_img/starship_background_light".
    set TargetLZPicker:style:hover:bg to "starship_img/starship_background_light".
    set TargetLZPicker:style:hover_on:bg to "starship_img/starship_background_light".
    set TargetLZPicker:style:active:bg to "starship_img/starship_background_light".
    set TargetLZPicker:style:active_on:bg to "starship_img/starship_background_light".
    set TargetLZPicker:style:focused:bg to "starship_img/starship_background_light".
    set TargetLZPicker:style:focused_on:bg to "starship_img/starship_background_light".
    if RSS or KSRSS {
        set TargetLZPicker:maxvisible to 6.
        set TargetLZPicker:options to list("<color=grey><b>Select existing LZ</b></color>", "<b><color=white>Current Impact</color></b>", "<b><color=white>Launch Site</color></b>", "<b><color=white>Off-Shore</color></b>", "<b><color=white>Off-Shore Boca Chica</color></b>").
    }
    else {
        set TargetLZPicker:maxvisible to 8.
        set TargetLZPicker:options to list("<color=grey><b>Select existing LZ</b></color>", "<b><color=white>Current Impact</color></b>", "<b><color=white>Launch Site</color></b>", "<b><color=white>Dessert</color></b>", "<b><color=white>Woomerang</color></b>", "<b><color=white>Off-Shore</color></b>","<b><color=white>Baikerbanur</color></b>").
    }
    set TargetLZPicker:tooltip to "Select a predefined Landing Zone here:  e.g.  KSC, Off-Shore".
local setting3label is settingsstackvlayout1:addlabel("<b>Launch Inclination (°)</b>").
    set setting3label:style:margin:left to 10.
    set setting3label:style:fontsize to 19.
    set setting3label:style:wordwrap to false.
    set setting3label:style:width to 225.
    set setting3label:tooltip to "Set Launch Inclination here:    > 0 = North  /  < 0 = South".
local setting3 is settingsstackvlayout2:addtextfield("0°").
    set setting3:style:width to 175.

local settingscheckboxes is settingsstackvlayout3:addvbox().
    set settingscheckboxes:style:vstretch to 1.
    set settingscheckboxes:style:margin:right to 0.
    set settingscheckboxes:style:bg to "starship_img/starship_main_square_bg".
local quicksetting1 is settingscheckboxes:addcheckbox("<b>Auto-Stack</b>").
    set quicksetting1:style:margin:top to 12.
    set quicksetting1:style:margin:left to 10.
    set quicksetting1:style:fontsize to 14.
    set quicksetting1:style:width to 145.
    set quicksetting1:style:height to 24.
    set quicksetting1:style:overflow:right to -130.
    set quicksetting1:style:overflow:left to -3.
    set quicksetting1:style:overflow:top to -4.
    set quicksetting1:style:overflow:bottom to -9.
    set quicksetting1:tooltip to "Auto stacks both Ship and Booster (unable in RSS)".
local quicksetting2 is settingscheckboxes:addcheckbox("<b>  KX800</b>").
    set quicksetting2:style:fontsize to 14.
    set quicksetting2:style:margin:left to 10.
    set quicksetting2:style:bg to "starship_img/starship_toggle_off".
    set quicksetting2:style:on:bg to "starship_img/starship_toggle_on".
    set quicksetting2:style:hover:bg to "starship_img/starship_toggle_hover".
    set quicksetting2:style:hover_on:bg to "starship_img/starship_toggle_hover".
    set quicksetting2:style:active:bg to "starship_img/starship_toggle_off".
    set quicksetting2:style:active_on:bg to "starship_img/starship_toggle_on".
    set quicksetting2:style:width to 145.
    set quicksetting2:style:height to 24.
    set quicksetting2:style:overflow:right to -122.
    set quicksetting2:style:overflow:left to -3.
    set quicksetting2:style:overflow:top to -4.
    set quicksetting2:style:overflow:bottom to -9.
    set quicksetting2:tooltip to "kOS CPU speed. KX2000 = 2.5x faster, but also 2.5x heavier on performance".
local quicksetting3 is settingscheckboxes:addcheckbox("<b>Log Data</b>").
    set quicksetting3:toggle to true.
    set quicksetting3:style:fontsize to 14.
    set quicksetting3:style:margin:left to 10.
    set quicksetting3:style:width to 145.
    set quicksetting3:style:height to 24.
    set quicksetting3:style:overflow:right to -130.
    set quicksetting3:style:overflow:left to -3.
    set quicksetting3:style:overflow:top to -4.
    set quicksetting3:style:overflow:bottom to -9.
    set quicksetting3:tooltip to "Flight Data Recorder. Saves data in 'KSP folder'/Ships/Script".
local quicksetting4 is settingscheckboxes:addcheckbox("<b>Hide on F2</b>").
    set quicksetting4:toggle to true.
    set quicksetting4:style:fontsize to 14.
    set quicksetting4:style:margin:left to 10.
    set quicksetting4:style:width to 145.
    set quicksetting4:style:height to 24.
    set quicksetting4:style:overflow:right to -130.
    set quicksetting4:style:overflow:left to -3.
    set quicksetting4:style:overflow:top to -4.
    set quicksetting4:style:overflow:bottom to -9.
    set quicksetting4:tooltip to "Hide UI and Telemetry on F2".


set setting1:onconfirm to {
    parameter value.
    if not SettingCoordinatesInProgress {
        set SettingCoordinatesInProgress to true.
        if value = "" or not (value:contains(",")) {
            if homeconnection:isconnected {
                if exists("0:/settings.json") {
                    if L:haskey("Launch Coordinates") {
                        set value to L["Launch Coordinates"].
                        set value2 to value:split(",").
                        set landingzone to latlng(value2[0]:toscalar, value2[1]:toscalar).
                        print "Launch Coordinates set instead".
                    }
                }
            }
            else {
                set value to DefaultLaunchSite.
                set value2 to value:split(",").
                set landingzone to latlng(value2[0]:toscalar, value2[1]:toscalar).
                print "Default KSC Pad Coordinates set instead".
            }
            set setting1:text to value.
            SaveToSettings("Landing Coordinates", value).
        }
        else {
            set value to value:split(",").
            if value[0]:toscalar(-9999) = -9999 or value[1]:toscalar(-9999) = -9999 {
                set value to DefaultLaunchSite.
                set value2 to value:split(",").
                set landingzone to latlng(value2[0]:toscalar, value2[1]:toscalar).
                set setting1:text to value.
                SaveToSettings("Landing Coordinates", value).
                print "Default KSC Pad Coordinates set due to input error".
            }
            else {
                set landingzone to latlng(value[0]:toscalar, value[1]:toscalar).
                SaveToSettings("Landing Coordinates", (value[0]:toscalar + "," + value[1]:toscalar):tostring).
                print "Landing Coordinates set: " + landingzone.
            }
        }
        if KUniverse:activevessel = vessel(ship:name) {
            ADDONS:TR:SETTARGET(landingzone).
        }
        set SettingCoordinatesInProgress to false.
    }
}.


set setting2:ontoggle to {
    parameter pressed.
    if pressed {
        SaveToSettings("Tooltips", "true").
        set setting2:text to "<b>  Don't show Tooltips</b>".
    }
    if not pressed {
        SaveToSettings("Tooltips", "false").
        set setting2:text to "<b>  Show Tooltips</b>".
    }
}.


set TargetLZPicker:onchange to {
    parameter choice.
    if choice = "<b><color=white>Launch Site</color></b>" {
        if RSS {
            if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                if L:haskey("Launch Coordinates") {
                    set LSCoords to L["Launch Coordinates"].
                }
            }
            if LSCoords = "-0.0972,-74.5577" set LSCoords to "28.549072,-80.655925".
            set setting1:text to LSCoords.
            set landingzone to latlng(LSCoords:split(",")[0]:toscalar,LSCoords:split(",")[1]:toscalar).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", LSCoords).
            }
        }
        else if KSRSS {
            if RESCALE and bodyexists("Kerbin") {
                if exists("0:/settings.json") {
                    set L to readjson("0:/settings.json").
                    if L:haskey("Launch Coordinates") {
                        set LSCoords to L["Launch Coordinates"].
                    }
                }
            }
            else {
                if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                if L:haskey("Launch Coordinates") {
                    set LSCoords to L["Launch Coordinates"].
                }
                if LSCoords = "-0.0972,-74.5577" set LSCoords to "28.497545,-80.535394".
            }
            set setting1:text to LSCoords.
            set landingzone to latlng(LSCoords:split(",")[0]:toscalar,LSCoords:split(",")[1]:toscalar).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", LSCoords).
            }
            }
        }
        else {
            if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                if L:haskey("Launch Coordinates") {
                    set LSCoords to L["Launch Coordinates"].
                }
            }
            set setting1:text to LSCoords.
            set landingzone to latlng(LSCoords:split(",")[0]:toscalar,LSCoords:split(",")[1]:toscalar).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", LSCoords).
            }
        }
        if KUniverse:activevessel = vessel(ship:name) {
            ADDONS:TR:SETTARGET(landingzone).
        }
    }
    if choice = "<b><color=white>Dessert</color></b>" {
        set setting1:text to "-6.5604,-143.95".
        set landingzone to latlng(-6.5604,-143.95).
        if homeconnection:isconnected {
            SaveToSettings("Landing Coordinates", "-6.5604,-143.95").
        }
        if KUniverse:activevessel = vessel(ship:name) {
            ADDONS:TR:SETTARGET(landingzone).
        }
    }
    if choice = "<b><color=white>Woomerang</color></b>" {
        set setting1:text to "45.2896,136.11".
        set landingzone to latlng(45.2896,136.11).
        if homeconnection:isconnected {
            SaveToSettings("Landing Coordinates", "45.2896,136.11").
        }
        if KUniverse:activevessel = vessel(ship:name) {
            ADDONS:TR:SETTARGET(landingzone).
        }
    }
    if choice = "<b><color=white>Baikerbanur</color></b>" {
        set setting1:text to "20.6635,-146.4210".
        set landingzone to latlng(20.6635,-146.4210).
        if homeconnection:isconnected {
            SaveToSettings("Landing Coordinates", "20.6635,-146.4210").
        }
        if KUniverse:activevessel = vessel(ship:name) {
            ADDONS:TR:SETTARGET(landingzone).
        }
    }
    if choice = "<b><color=white>Off-Shore</color></b>" {
        if not RSS and not KSRSS {
            set setting1:text to "-0.0970,-74.2".
            set landingzone to latlng(-0.0970,-74.2).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", "-0.0970,-74.2").
            }
            if KUniverse:activevessel = vessel(ship:name) {
                ADDONS:TR:SETTARGET(landingzone).
            }
        } else if RSS {
            set setting1:text to "28.497545,-80.46".
            set landingzone to latlng(28.497545,-80.46).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", "28.497545,-80.46").
            }
            if KUniverse:activevessel = vessel(ship:name) {
                ADDONS:TR:SETTARGET(landingzone).
            }
        } else {
            set setting1:text to "28.50895,-80.4".
            set landingzone to latlng(28.50895,-80.4).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", "28.50895,-80.4").
            }
            if KUniverse:activevessel = vessel(ship:name) {
                ADDONS:TR:SETTARGET(landingzone).
            }
        }
    }
    if choice = "<b><color=white>Off-Shore Boca Chica</color></b>" {
        if RSS {
            set setting1:text to "25.9965,-97.075".
            set landingzone to latlng(25.9965,-97.075).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", "25.9965,-97.075").
            }
            if KUniverse:activevessel = vessel(ship:name) {
                ADDONS:TR:SETTARGET(landingzone).
            }
        } else {
            set setting1:text to "25.9965,-97.07".
            set landingzone to latlng(25.9965,-97.070).
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", "25.9965,-97.070").
            }
            if KUniverse:activevessel = vessel(ship:name) {
                ADDONS:TR:SETTARGET(landingzone).
            }
        }
    }
    if choice = "<b><color=white>Current Impact</color></b>" {
        if addons:tr:hasimpact {
            set impactpos to addons:tr:impactpos.
            set impactpos to latlng(round(impactpos:lat, 4), round(impactpos:lng, 4)).
            set landingzone to impactpos.
            set impactpos to impactpos:lat + "," + impactpos:lng.
            set setting1:text to impactpos.
            if homeconnection:isconnected {
                SaveToSettings("Landing Coordinates", impactpos).
            }
            if KUniverse:activevessel = vessel(ship:name) {
                ADDONS:TR:SETTARGET(landingzone).
            }
        }
    }
}.


set setting3:onconfirm to {
    parameter value.
    if value:contains("°") {
        set value to value:split("°")[0]:toscalar(0).
        if value > 180 {
            set value to 180.
        }
        if value < -180 {
            set value to -180.
        }
        SaveToSettings("Launch Inclination", value).
        set setting3:text to (value + "°").
    }
    else if value:toscalar(9999) = 9999 {
        set value to 0.
        SaveToSettings("Launch Inclination", value).
        set setting3:text to (value + "°").
    }
    else {
        set value to value:toscalar(0).
        if value > 180 {
            set value to 180.
        }
        if value < -180 {
            set value to -180.
        }
        SaveToSettings("Launch Inclination", value).
        set setting3:text to (value + "°").
    }
}.

set quicksetting1:ontoggle to {
    parameter pressed.
    if pressed {
        SaveToSettings("Auto-Stack", "true").
    }
    if not pressed {
        SaveToSettings("Auto-Stack", "false").
    }
}.


set quicksetting2:ontoggle to {
    parameter pressed.
    if pressed {
        SaveToSettings("CPU_SPD", "1600").
        set quicksetting2:text to "<b>  KX800</b>".
        set CPUSPEED to 1600.
        set config:ipu to CPUSPEED.
    }
    if not pressed {
        SaveToSettings("CPU_SPD", "2000").
        set quicksetting2:text to "<b>  KX2000</b>".
        set CPUSPEED to 2000.
        set config:ipu to CPUSPEED.
    }
}.


set quicksetting3:ontoggle to {
    parameter pressed.
    if pressed {
        if homeconnection:isconnected {
            if exists("0:/LaunchData.csv") {
                if ship:status = "PRELAUNCH" {
                    deletepath("0:/LaunchData.csv").
                }
            }
            if exists("0:/LandingData.csv") {
                deletepath("0:/LandingData.csv").
            }
            if exists("0:/FlightData.txt") {
                deletepath("0:/FlightData.txt").
            }
            if defined PrevLogTime {
                unset PrevLogTime.
            }
            SaveToSettings("Log Data", "true").
            set Logging to true.
            LogToFile("Flight Data Recorder Started").
        }
        else {
            set quicksetting3:text to "<b><color=red>Log Data</color></b>".
            wait 0.25.
            set quicksetting3:text to "<b>Log Data</b>".
            set quicksetting3:pressed to false.
        }
    }
    if not pressed {
        SaveToSettings("Log Data", "false").
        set Logging to false.
    }
}.
set quicksetting4:ontoggle to {
    parameter pressed.
    if pressed {
        SaveToSettings("ObeyHideUI", "true").
        set config:obeyhideui to true.
    }
    if not pressed {
        SaveToSettings("ObeyHideUI", "false").
        set config:obeyhideui to false.
    }
}.

local cargostackhlayout to cargostack:addhlayout().
    set cargostackhlayout:style:bg to "starship_img/starship_main_square_bg".
local cargostackvlayout1 is cargostackhlayout:addvlayout().
local cargostackvlayout2 is cargostackhlayout:addvlayout().
local cargostackvlayout3 is cargostackhlayout:addvlayout().
local cargostackvlayout4 is cargostackhlayout:addvlayout().
local cargostackvlayout5 is cargostackhlayout:addvlayout().
local cargostackvlayout6 is cargostackhlayout:addvlayout().
local cargo1label is cargostackvlayout1:addlabel("<b>Hatch:</b>").
    set cargo1label:style:fontsize to 20.
    set cargo1label:style:width to 75.
    set cargo1label:style:wordwrap to false.
    set cargo1label:style:align to "CENTER".
    set cargo1label:style:margin:top to 7.
local cargo1text is cargostackvlayout2:addlabel("Locked").
    set cargo1text:style:fontsize to 19.
    set cargo1text:style:width to 75.
    set cargo1text:style:margin:top to 7.
    set cargo1text:tooltip to "Door Status".
local cargo1button is cargostackvlayout3:addbutton("<>").
    set cargo1button:style:align to "CENTER".
    set cargo1button:style:width to 35.
    set cargo1button:style:height to 25.
    set cargo1button:style:fontsize to 20.
    set cargo1button:style:margin:top to 7.
    set cargo1button:tooltip to "Open/Close the Hatch/Cargo Door".
local cargoimage is cargostackvlayout4:addlabel().
    set cargoimage:style:width to 80.
    set cargoimage:style:height to 100.
    set cargoimage:style:margin:top to 7.
    set cargoimage:style:bg to "starship_img/starship_cargobay_closed".
    set cargoimage:tooltip to "Visual Representation of current hatch status".
local cargo1label2 is cargostackvlayout5:addlabel("<b>Cargo:</b>").
    set cargo1label2:style:width to 100.
    set cargo1label2:style:fontsize to 20.
    set cargo1label2:style:wordwrap to false.
    set cargo1label2:style:align to "CENTER".
    set cargo1label2:style:margin:top to 7.
    set cargo1label2:tooltip to "Cargo found onboard will be shown here".
local cargo2label is cargostackvlayout1:addlabel("<b><color=grey>Winch:</color></b>").
    set cargo2label:style:align to "CENTER".
    set cargo2label:style:margin:top to 25.
    set cargo2label:style:fontsize to 20.
    set cargo2label:tooltip to "not yet implemented".
local cargo2extend is cargostackvlayout2:addbutton("<color=grey><</color>").
    set cargo2extend:style:margin:top to 10.
    set cargo2extend:style:margin:right to 10.
    set cargo2extend:style:width to 25.
    set cargo2extend:style:height to 25.
    set cargo2extend:style:fontsize to 20.
    set cargo2extend:tooltip to "not yet implemented".
local cargo2retract is cargostackvlayout3:addbutton("<color=grey>></color>").
    set cargo2retract:style:margin:top to 10.
    set cargo2retract:style:width to 25.
    set cargo2retract:style:height to 25.
    set cargo2retract:style:fontsize to 20.
    set cargo2retract:tooltip to "not yet implemented".
local cargo2label2 is cargostackvlayout5:addlabel("-").
    set cargo2label2:style:width to 100.
    set cargo2label2:style:fontsize to 19.
    set cargo2label2:style:wordwrap to false.
    set cargo2label2:style:align to "CENTER".
    set cargo2label2:style:margin:top to 7.
    set cargo2label2:style:textcolor to grey.
    set cargo2label2:tooltip to "Cargo Mass in kg".
local cargo3lower is cargostackvlayout2:addbutton("<color=grey>v</color>").
    set cargo3lower:style:margin:top to 10.
    set cargo3lower:style:margin:right to 10.
    set cargo3lower:style:width to 25.
    set cargo3lower:style:height to 25.
    set cargo3lower:style:fontsize to 20.
    set cargo3lower:tooltip to "not yet implemented".
local cargo3raise is cargostackvlayout3:addbutton("<color=grey>^</color>").
    set cargo3raise:style:margin:top to 10.
    set cargo3raise:style:width to 25.
    set cargo3raise:style:height to 25.
    set cargo3raise:style:fontsize to 20.
    set cargo3raise:tooltip to "not yet implemented".
local cargo3label2 is cargostackvlayout5:addlabel("-").
    set cargo3label2:style:width to 100.
    set cargo3label2:style:fontsize to 19.
    set cargo3label2:style:wordwrap to false.
    set cargo3label2:style:align to "CENTER".
    set cargo3label2:style:margin:top to 7.
    set cargo3label2:style:textcolor to grey.
    set cargo3label2:tooltip to "index units define the Center of Gravity of the Ship (max " + MaxIU + " i.u. for re-entry)".
    
local cargocheckboxes is cargostackvlayout6:addvbox().
    set cargocheckboxes:style:margin:right to 0.
    set cargocheckboxes:style:vstretch to 1.
    set cargocheckboxes:style:bg to "starship_img/starship_main_square_bg".
local quickcargo1 is cargocheckboxes:addcheckbox("<b>Dome Light</b>").
    set quickcargo1:style:margin:top to 12.
    set quickcargo1:style:margin:left to 10.
    set quickcargo1:style:fontsize to 18.
    set quickcargo1:style:width to 150.
    set quickcargo1:style:height to 29.
    set quickcargo1:style:overflow:right to -130.
    set quickcargo1:style:overflow:left to -3.
    set quickcargo1:style:overflow:top to -4.
    set quickcargo1:style:overflow:bottom to -9.
    set quickcargo1:tooltip to "Toggle Dome Light (function to be expanded)".
local quickcargo2 is cargocheckboxes:addcheckbox("<b>Solar Panels</b>").
    set quickcargo2:style:margin:left to 10.
    set quickcargo2:style:fontsize to 18.
    set quickcargo2:style:width to 150.
    set quickcargo2:style:height to 29.
    set quickcargo2:style:overflow:right to -130.
    set quickcargo2:style:overflow:left to -3.
    set quickcargo2:style:overflow:top to -4.
    set quickcargo2:style:overflow:bottom to -9.
    set quickcargo2:tooltip to "Toggle Solar Panels".
local quickcargo3 is cargocheckboxes:addcheckbox("<b><color=grey>LR Antenna</color></b>").
    set quickcargo3:style:margin:left to 10.
    set quickcargo3:style:fontsize to 18.
    set quickcargo3:style:width to 150.
    set quickcargo3:style:height to 29.
    set quickcargo3:style:overflow:right to -130.
    set quickcargo3:style:overflow:left to -3.
    set quickcargo3:style:overflow:top to -4.
    set quickcargo3:style:overflow:bottom to -9.
    set quickcargo3:tooltip to "not yet implemented".

set quickcargo1:ontoggle to {
    parameter click.
    if click {
        lights on.
    }
    else {
        lights off.
    }
}.

set quickcargo2:ontoggle to {
    parameter click.
    if click {
        panels on.
    }
    else {
        panels off.
    }
}.

set quickcargo3:ontoggle to {
    parameter click.
    if click {

    }
    else {

    }
}.

set cargo1button:onclick to {
    set CargoBayOperationComplete to false.
    set CargoBayDoorHalfOpen to false.
    set CargoBayOperationStart to time:seconds.
    if ShipType:contains("Cargo") {
        for x in range(0, Nose:modules:length) {
            if Nose:getmodulebyindex(x):hasaction("toggle cargo door") {
                Nose:getmodulebyindex(x):DoAction("toggle cargo door", true).
            }
        }
    } else if ShipType:contains("PEZ") {
        for x in range(0, Nose:modules:length) {
            if Nose:getmodulebyindex(x):hasaction("toggle pez door") {
                Nose:getmodulebyindex(x):DoAction("toggle pez door", true).
            }
        }
    }
    else {
        if Nose:getmodule("ModuleAnimateGeneric"):hasevent("open docking hatch") {
            for x in range(0, Nose:modules:length) {
                if Nose:getmodulebyindex(x):hasevent("open airlock") {
                    Nose:getmodulebyindex(x):DoEvent("open airlock").
                }
                if Nose:getmodulebyindex(x):hasevent("open docking hatch") {
                    Nose:getmodulebyindex(x):DoEvent("open docking hatch").
                }
            }
        }
        if Nose:getmodule("ModuleAnimateGeneric"):hasevent("close docking hatch") {
            for x in range(0, Nose:modules:length) {
                if Nose:getmodulebyindex(x):hasevent("close airlock") {
                    Nose:getmodulebyindex(x):DoEvent("close airlock").
                }
                if Nose:getmodulebyindex(x):hasevent("close docking hatch") {
                    Nose:getmodulebyindex(x):DoEvent("close docking hatch").
                }
            }
        }
    }
    LogToFile("Cargo Door Operation Requested").
}.
    

local attitudestackhlayout to attitudestack:addhlayout().
    set attitudestackhlayout:style:bg to "starship_img/starship_main_square_bg".
local attitudestackvlayout1 is attitudestackhlayout:addvlayout().
    set attitudestackvlayout1:style:vstretch to 1.
local attitudestackvlayout2 is attitudestackhlayout:addvlayout().
local attitudestackvlayout3 is attitudestackhlayout:addvlayout().
local attitudestackvlayout4 is attitudestackhlayout:addvlayout().
local attitudestackvlayout5 is attitudestackhlayout:addvlayout().
local attitude1label is attitudestackvlayout1:addlabel("<b>AoA & Roll command:</b>").
    set attitude1label:style:fontsize to 19.
    set attitude1label:style:align to "CENTER".
    set attitude1label:style:margin:left to 20.
    set attitude1label:style:margin:top to 7.
    set attitude1label:style:wordwrap to false.
    set attitude1label:tooltip to "Manual Attitude Control (Landing armed @ 10km Radar Altitude)".
local attitude1text is attitudestackvlayout3:addtextfield(aoa:tostring).
    set attitude1text:style:fontsize to 19.
    set attitude1text:style:margin:top to 10.
    set attitude1text:style:width to 50.
local attitude1text2 is attitudestackvlayout4:addtextfield("0").
    set attitude1text2:style:fontsize to 19.
    set attitude1text2:style:margin:top to 10.
    set attitude1text2:style:width to 60.
local attitude2label is attitudestackvlayout1:addlabel("AoA: -").
    set attitude2label:style:align to "CENTER".
    set attitude2label:style:margin:top to 10.
    set attitude2label:style:margin:left to 20.
    set attitude2label:style:fontsize to 19.
    set attitude2label:style:textcolor to grey.
    set attitude2label:tooltip to "Current AoA. Trk/X-Track Error shown when low enough".
    set attitude2label:style:wordwrap to false.
    set attitude2label:style:width to 200.
    set attitude2label:style:bg to "starship_img/attitude_page_background".
    set attitude2label:style:overflow:left to -155.
    set attitude2label:style:overflow:right to 25.
    set attitude2label:style:overflow:top to -5.
    set attitude2label:style:overflow:bottom to 40.
local attitude2up is attitudestackvlayout3:addbutton("^").
    set attitude2up:style:margin:top to 10.
    set attitude2up:style:margin:left to 17.
    set attitude2up:style:width to 25.
    set attitude2up:style:height to 25.
    set attitude2up:style:fontsize to 20.
local attitude3button is attitudestackvlayout1:addbutton("<b>RESET</b>").
    set attitude3button:style:margin:top to 12.
    set attitude3button:style:margin:left to 85.
    set attitude3button:style:width to 75.
    set attitude3button:style:height to 25.
    set attitude3button:style:fontsize to 18.
    set attitude3button:tooltip to "Reset to 60° Angle-of-Attack / 0° Roll".
local attitude3left is attitudestackvlayout2:addbutton("<").
    set attitude3left:style:margin:top to 65.
    set attitude3left:style:margin:left to 20.
    set attitude3left:style:width to 25.
    set attitude3left:style:height to 25.
    set attitude3left:style:fontsize to 20.
local attitude3right is attitudestackvlayout4:addbutton(">").
    set attitude3right:style:margin:top to 27.
    set attitude3right:style:width to 25.
    set attitude3right:style:height to 25.
    set attitude3right:style:fontsize to 20.
local attitude3down is attitudestackvlayout3:addbutton("v").
    set attitude3down:style:margin:top to 10.
    set attitude3down:style:margin:left to 17.
    set attitude3down:style:width to 25.
    set attitude3down:style:height to 25.
    set attitude3down:style:fontsize to 20.
local attituderadiobuttons is attitudestackvlayout5:addvbox().
    set attituderadiobuttons:style:margin:right to 0.
    set attituderadiobuttons:style:vstretch to 1.
    set attituderadiobuttons:style:bg to "starship_img/starship_main_square_bg".
local quickattitude1 is attituderadiobuttons:addradiobutton("<b>Off</b>").
    set quickattitude1:pressed to 1.
    set quickattitude1:style:margin:top to 12.
    set quickattitude1:style:margin:left to 10.
    set quickattitude1:style:fontsize to 18.
    set quickattitude1:style:width to 150.
    set quickattitude1:style:height to 29.
    set quickattitude1:style:overflow:right to -130.
    set quickattitude1:style:overflow:left to -3.
    set quickattitude1:style:overflow:top to -4.
    set quickattitude1:style:overflow:bottom to -9.
    set quickattitude1:tooltip to "Disable Attitude Control".
local quickattitude2 is attituderadiobuttons:addradiobutton("<b>ATT Control</b>").
    set quickattitude2:style:margin:left to 10.
    set quickattitude2:style:fontsize to 18.
    set quickattitude2:style:width to 150.
    set quickattitude2:style:height to 29.
    set quickattitude2:style:overflow:right to -130.
    set quickattitude2:style:overflow:left to -3.
    set quickattitude2:style:overflow:top to -4.
    set quickattitude2:style:overflow:bottom to -9.
    set quickattitude2:tooltip to "Manual Attitude Control (Landing armed @ 10km Radar Altitude)".
local quickattitude3 is attituderadiobuttons:addcheckbox("<b>RCS ON</b>").
    set quickattitude3:style:margin:left to 10.
    set quickattitude3:style:fontsize to 18.
    set quickattitude3:style:width to 150.
    set quickattitude3:style:height to 29.
    set quickattitude3:style:overflow:right to -130.
    set quickattitude3:style:overflow:left to -3.
    set quickattitude3:style:overflow:top to -4.
    set quickattitude3:style:overflow:bottom to -9.
    set quickattitude3:tooltip to "Force RCS ON during Attitude Control".

set attitude1text:onconfirm to {
    parameter string.
    if string = "" {
        set attitude1text:text to (aoa):tostring.
        set attpitch to aoa.
    }
    else {
        if string:toscalar(-9999) = -9999 {
            set attitude1text:text to (prevattpitch):tostring.
        }
        else {
            if string:toscalar > 85 {
                set attitude1text:text to (85):tostring.
                set attpitch to 85.
            }
            else if string:toscalar < 0 {
                set attitude1text:text to (0):tostring.
                set attpitch to 0.
            }
            else {
                set attpitch to string:toscalar.
            }
            set prevattpitch to attpitch.
        }
    }
}.

set attitude1text2:onconfirm to {
    parameter string.
    if string = "" {
        set attroll to 0.
        set attitude1text2:text to (0):tostring.
    }
    else {
        if string:toscalar(-9999) = -9999 {
            set attitude1text2:text to (prevattroll):tostring.
        }
        else {
            if string:toscalar > 60 {
                set attitude1text2:text to (60):tostring.
                set attroll to 60.
            }
            else if string:toscalar < -60 {
                set attitude1text2:text to (-60):tostring.
                set attroll to -60.
            }
            else {
                set attroll to string:toscalar.
            }
            set prevattroll to attroll.
        }
    }
}.

set quickattitude1:onclick to {
    set attitude2label:text to "<b><size=19>AoA: -</size></b>".
    set attitude2label:style:align to "CENTER".
    set attitude2label:style:textcolor to grey.
    set attitude2label:style:bg to "starship_img/attitude_page_background".
    if defined Nose {
        if ShipType:contains("Block1") and not ShipType:contains("EXP") {
            HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        }
        else  {
            Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        }
    }
    Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
    if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
        sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
    }
    unlock steering.
    SetPlanetData().
    sas on.
    rcs off.
    set quickstatus1:pressed to false.
    set attitude1text:text to (aoa):tostring.
    set attitude1text2:text to (0):tostring.
    set runningprogram to "None".
    LogToFile("Attitude Control Set to OFF").
}.

set quickattitude2:onclick to {
    if not AttitudeIsRunning {
        if ship:body:atm:exists {
            SetPlanetData().
            set AttitudeIsRunning to true.
            if LaunchButtonIsRunning or LandButtonIsRunning or ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                set quickattitude2:text to "<b><color=red>ATT Control</color></b>".
                wait 0.25.
                set quickattitude2:text to "<b>ATT Control</b>".
                set quickattitude1:pressed to true.
            }
            else {
                set attitudebutton:style:bg to "starship_img/starship_attitude_running".
                set attitudebutton:style:on:bg to "starship_img/starship_attitude_running_on".
                set attitudebutton:style:hover:bg to "starship_img/starship_attitude_running_hover".
                set attitudebutton:style:hover_on:bg to "starship_img/starship_attitude_running_on".
                set attitudebutton:style:active:bg to "starship_img/starship_attitude_running_hover".
                set attitudebutton:style:active_on:bg to "starship_img/starship_attitude_running_hover".
                SetPlanetData().
                set addons:tr:descentmodes to list(true, true, true, true).
                set addons:tr:descentgrades to list(false, false, false, false).
                set addons:tr:descentangles to DescentAngles.
                LogToFile("Attitude Control Set to ON").
                Droppriority().
                sas off.
                set quickstatus1:pressed to true.
                if AbortLaunchInProgress {
                    set quickattitude3:pressed to true.
                }
                set quickattitude2:text to "<b><color=green>ATT Control</color></b>".
                set attpitch to attitude1text:text:toscalar.
                set attroll to attitude1text2:text:toscalar.
                SetRadarAltitude().
                setflaps(FWDFlapDefault, AFTFlapDefault, 1, 30).
                lock steering to AttitudeSteering().
                until quickattitude1:pressed or RadarAlt < 10000 {
                    AttitudeData().
                }
                if RadarAlt < 10000 {
                    unlock steering.
                    set quickattitude1:pressed to true.
                    ShowHomePage().
                    sas on.
                    ReEntryAndLand().
                }
                set quickattitude2:text to "<b>ATT Control</b>".
                set attitudebutton:style:bg to "starship_img/starship_attitude".
                set attitudebutton:style:on:bg to "starship_img/starship_attitude_on".
                set attitudebutton:style:hover:bg to "starship_img/starship_attitude_hover".
                set attitudebutton:style:hover_on:bg to "starship_img/starship_attitude_on".
                set attitudebutton:style:active:bg to "starship_img/starship_attitude_hover".
                set attitudebutton:style:active_on:bg to "starship_img/starship_attitude_hover".
                LogToFile("Attitude Control Cancelled").
            }
            set AttitudeIsRunning to false.
        }
        else {
            set quickattitude2:text to "<b><color=red>ATT Control</color></b>".
            wait 0.25.
            set quickattitude2:text to "<b>ATT Control</b>".
            set quickattitude1:pressed to true.
        }
    }
}.

function AttitudeSteering {
    if time:seconds > TimeSinceLastAttSteering + 0.2 {
        set result to srfprograde * R(- attpitch * cos(attroll), attpitch * sin(attroll), 0).
        set TimeSinceLastAttSteering to time:seconds.
        return lookdirup(result:vector, vxcl(velocity:surface, result:vector)).
    }
    else {
        return lookdirup(result:vector, vxcl(velocity:surface, result:vector)).
    }
}


function AttitudeData {
    if quickattitude3:pressed {rcs on.} else {rcs off.}
    if airspeed < 450 and kuniverse:timewarp:warp > 1 {set kuniverse:timewarp:warp to 1.}
    set runningprogram to "Attitude (Landing Armed)".
    set status1:style:textcolor to green.

    set LngLatErrorList to LngLatError().

    if attitude1text:text:toscalar(-9999) = -9999 {}
    else {
        if attitude1text:text:toscalar = attpitch {}
        else {
            set attpitch to attitude1text:text:toscalar.
        }
    }
    if attitude1text2:text:toscalar(-9999) = -9999 {}
    else {
        if attitude1text2:text:toscalar = attroll {}
        else {
            set attroll to attitude1text2:text:toscalar.
        }
    }

    if RadarAlt > 35000 {
        set attitude2label:style:align to "CENTER".
        set attitude2label:text to "<b><size=19><color=magenta>AoA: " + round(vang(ship:facing:forevector, velocity:surface), 1) + "°</color></size></b>".
        set attitude2label:style:bg to "starship_img/attitude_page_background".
    }
    else {
        set attitude2label:style:bg to "".
        set attitude2label:style:align to "LEFT".
        if addons:tr:hasimpact {
            set attitude2label:text to "<b><size=15><color=magenta>AoA: " + round(vang(ship:facing:forevector, velocity:surface), 1) + "°</color>  <color=cyan>Trk: " + round(LngLatErrorList[0]) + "m X-Trk: " + round(LngLatErrorList[1]) + "m</color></size></b>".
        }
        else {
            set attitude2label:text to "<b><size=19><color=magenta>AoA: " + round(vang(ship:facing:forevector, velocity:surface), 1) + "°</color></size></b>".
        }
    }

    if RadarAlt < 10000 and not ClosingIsRunning {
        if abs(LngLatErrorList[0]) > 500 or abs(LngLatErrorList[1]) > 250 {
            set message3:style:textcolor to yellow.
        }
        else {
            set message3:style:textcolor to white.
        }
    }
    BackGroundUpdate().
}


set attitude2up:onclick to {
    if attpitch = 85 {}
    else {
        set attpitch to attpitch + 1.
        set attitude1text:text to (attpitch):tostring.
    }
}.
set attitude3down:onclick to {
    if attpitch = 0 {}
    else {
        set attpitch to attpitch - 1.
        set attitude1text:text to (attpitch):tostring.
    }
}.
set attitude3left:onclick to {
    if attroll = -60 {}
    else {
        set attroll to attroll - 1.
        set attitude1text2:text to (attroll):tostring.
    }
}.
set attitude3right:onclick to {
    if attroll = 60 {}
    else {
        set attroll to attroll + 1.
        set attitude1text2:text to (attroll):tostring.
    }
}.
set attitude3button:onclick to {
    set attpitch to aoa.
    set attroll to 0.
    set attitude1text:text to (attpitch):tostring.
    set attitude1text2:text to (attroll):tostring.
}.



local statusstackhlayout to statusstack:addhlayout().
    set statusstackhlayout:style:bg to "starship_img/starship_main_square_bg".
local statusstackvlayout1 is statusstackhlayout:addvlayout().
    set statusstackvlayout1:style:vstretch to 1.
local statusstackvlayout2 is statusstackhlayout:addvlayout().
local statusstackvlayout3 is statusstackhlayout:addvlayout().
local statusstackvlayout4 is statusstackhlayout:addvlayout().
local statusstackvlayout5 is statusstackhlayout:addvlayout().
local statusstackvlayout6 is statusstackhlayout:addvlayout().

    
local status1label1 is statusstackvlayout1:addlabel().
    set status1label1:style:margin:left to 10.
    set status1label1:style:margin:top to 25.
    set status1label1:style:width to 50.
    set status1label1:style:fontsize to 19.
    set status1label1:style:align to "CENTER".
    set status1label1:style:wordwrap to false.
    set status1label1:tooltip to "Left Hand Forward Flap Angle Command".
local status1label2 is statusstackvlayout2:addlabel("<b>FLAP      ANGLE</b>").
    set status1label2:style:margin:left to 5.
    set status1label2:style:margin:top to 3.
    set status1label2:style:width to 50.
    set status1label2:style:align to "CENTER".
    set status1label2:style:fontsize to 18.
    set status1label2:style:overflow:left to 50.
    set status1label2:style:overflow:right to 0.
    set status1label2:style:wordwrap to false.
local status1label3 is statusstackvlayout3:addlabel().
    set status1label3:style:margin:top to 25.
    set status1label3:style:fontsize to 19.
    set status1label3:style:align to "LEFT".
    set status1label3:style:wordwrap to false.
    set status1label3:tooltip to "Right Hand Forward Flap Angle Command".
local status1label4 is statusstackvlayout4:addlabel().
    set status1label4:style:margin:top to 5.
    set status1label4:style:margin:left to 20.
    set status1label4:style:fontsize to 16.
    set status1label4:style:align to "LEFT".
    set status1label4:style:width to 110.
    set status1label4:style:wordwrap to false.
    set status1label4:tooltip to "Current Angle-of-Attack".
local status1label5 is statusstackvlayout5:addlabel().
    set status1label5:style:margin:top to 5.
    set status1label5:style:margin:left to 20.
    set status1label5:style:fontsize to 16.
    set status1label5:style:align to "LEFT".
    set status1label5:style:width to 105.
    set status1label5:style:wordwrap to false.
    set status1label5:tooltip to "Current Ship Mass in metric tons".
    
local status2label1 is statusstackvlayout1:addlabel("").
    set status2label1:style:textcolor to grey.
    set status2label1:style:margin:left to 5.
    set status2label1:style:width to 50.
    set status2label1:style:wordwrap to false.
    set status2label1:style:fontsize to 12.
    set status2label1:style:align to "LEFT".
    //set status2label1:tooltip to "Left Hand Heat-Tile Surface Temperature".
local status2label2 is statusstackvlayout2:addlabel().
    set status2label2:style:bg to "starship_img/starship_symbol".
    set status2label2:style:margin:top to 3.
    set status2label2:style:width to 50.
    set status2label2:style:height to 50.
    set status2label2:style:overflow:top to 25.
    set status2label2:style:overflow:bottom to 25.
    set status2label2:style:overflow:left to 1.
    set status2label2:style:overflow:right to -19.
    set status2label2:tooltip to "Visual Representation of the Hull".
    
local status2label3 is statusstackvlayout3:addlabel(" ").
    set status2label3:style:textcolor to grey.
    set status2label3:style:width to 50.
    set status2label3:style:wordwrap to false.
    set status2label3:style:fontsize to 12.
    set status2label3:style:align to "CENTER".
    //set status2label3:tooltip to "Right Hand Heat-Tile Surface Temperature".
local status2label4 is statusstackvlayout4:addlabel().
    set status2label4:style:fontsize to 16.
    set status2label4:style:align to "LEFT".
    set status2label4:style:margin:left to 20.
    set status2label4:style:wordwrap to false.
    set status2label4:style:width to 110.
    set status2label4:style:bg to "starship_img/starship_background_white".
    set status2label4:style:border:h to 10.
    set status2label4:style:border:v to 10.
    set status2label4:style:overflow:left to -135.
    set status2label4:style:overflow:right to 128.
    set status2label4:style:overflow:bottom to -1.
    set status2label4:tooltip to "Dynamic Pressure in kPa (orange during max-Q at launch)".
local status2label5 is statusstackvlayout5:addlabel().
    set status2label5:style:margin:left to 20.
    set status2label5:style:fontsize to 16.
    set status2label5:style:align to "CENTER".
    set status2label5:style:wordwrap to false.
    set status2label5:style:width to 105.
    set status2label5:style:bg to "starship_img/starship_background_dark_opacity0".
    set status2label5:style:border:h to 10.
    set status2label5:style:border:v to 10.
    set status2label5:tooltip to "% Methane Fuel Remaining".
    
local status3label1 is statusstackvlayout1:addlabel().
    set status3label1:style:margin:left to 10.
    set status3label1:style:width to 50.
    set status3label1:style:fontsize to 19.
    set status3label1:style:align to "CENTER".
    set status3label1:style:wordwrap to false.
    set status3label1:tooltip to "Left Hand Aft Flap Angle Command".
local status3label3 is statusstackvlayout3:addlabel().
    set status3label3:style:width to 50.
    set status3label3:style:fontsize to 19.
    set status3label3:style:align to "LEFT".
    set status3label3:style:wordwrap to false.
    set status3label3:tooltip to "Right Hand Aft Flap Angle Command".
local status3label4 is statusstackvlayout4:addlabel().
    set status3label4:style:fontsize to 16.
    set status3label4:style:align to "LEFT".
    set status3label4:style:margin:left to 20.
    set status3label4:style:wordwrap to false.
    set status3label4:style:width to 110.
    set status3label4:style:bg to "starship_img/starship_background_white".
    set status3label4:style:border:h to 10.
    set status3label4:style:border:v to 10.
    set status3label4:style:overflow:left to -135.
    set status3label4:style:overflow:right to 128.
    set status3label4:style:overflow:bottom to -1.
    set status3label4:tooltip to "Current Acceleration in G-Force (1G = Kerbin: 9.81 m/s/s)".
local status3label5 is statusstackvlayout5:addlabel().
    set status3label5:style:margin:left to 20.
    set status3label5:style:fontsize to 16.
    set status3label5:style:align to "CENTER".
    set status3label5:style:wordwrap to false.
    set status3label5:style:width to 105.
    set status3label5:style:bg to "starship_img/starship_background_dark_opacity0".
    set status3label5:style:border:h to 10.
    set status3label5:style:border:v to 10.
    set status3label5:tooltip to "% Liquid Oxygen Fuel Remaining".
    
local status4label4 is statusstackvlayout4:addlabel().
    set status4label4:style:fontsize to 16.
    set status4label4:style:align to "LEFT".
    set status4label4:style:margin:left to 20.
    set status4label4:style:wordwrap to false.
    set status4label4:style:width to 110.
    set status4label4:style:height to 19.
    set status4label4:tooltip to "Mach Nr. / Ground Speed / Orbital Speed".
local status4label5 is statusstackvlayout5:addlabel().
    set status4label5:style:margin:left to 20.
    set status4label5:style:fontsize to 16.
    set status4label5:style:align to "LEFT".
    set status4label5:style:wordwrap to false.
    set status4label5:style:width to 105.
    set status4label5:style:height to 19.
    set status4label5:tooltip to "Vertical Speed in m/s".

local statuscheckboxes is statusstackvlayout6:addvbox().
    set statuscheckboxes:style:margin:right to 0.
    set statuscheckboxes:style:vstretch to 1.
    set statuscheckboxes:style:bg to "starship_img/starship_main_square_bg".
local quickstatus1 is statuscheckboxes:addcheckbox("<b>Flaps</b>").
    set quickstatus1:style:margin:top to 12.
    set quickstatus1:style:margin:left to 10.
    set quickstatus1:style:fontsize to 18.
    set quickstatus1:style:width to 150.
    set quickstatus1:style:height to 29.
    set quickstatus1:style:overflow:right to -130.
    set quickstatus1:style:overflow:left to -3.
    set quickstatus1:style:overflow:top to -4.
    set quickstatus1:style:overflow:bottom to -9.
    set quickstatus1:tooltip to "Activate/Deactivate Flap Steering".
local quickstatus2 is statuscheckboxes:addcheckbox("<b>Lights</b>").
    set quickstatus2:style:margin:left to 10.
    set quickstatus2:style:fontsize to 18.
    set quickstatus2:style:width to 150.
    set quickstatus2:style:height to 29.
    set quickstatus2:style:overflow:right to -130.
    set quickstatus2:style:overflow:left to -3.
    set quickstatus2:style:overflow:top to -4.
    set quickstatus2:style:overflow:bottom to -9.
    set quickstatus2:tooltip to "Lights on/Lights off".
local quickstatus3 is statuscheckboxes:addcheckbox("<b>Gear</b>").
    set quickstatus3:style:margin:left to 10.
    set quickstatus3:style:fontsize to 18.
    set quickstatus3:style:wordwrap to false.
    set quickstatus3:style:width to 150.
    set quickstatus3:style:height to 29.
    set quickstatus3:style:overflow:right to -130.
    set quickstatus3:style:overflow:left to -3.
    set quickstatus3:style:overflow:top to -4.
    set quickstatus3:style:overflow:bottom to -9.
    set quickstatus3:tooltip to "Extend/Retract Gear".
    

set quickstatus1:ontoggle to {
    parameter click.
    if click {
        if ship:status = "PRELAUNCH" or LaunchButtonIsRunning or runningprogram = "After Landing" or runningprogram = "Landing" or runningprogram = "Final Approach" or runningprogram = "Venting Fuel.." {
            set quickstatus1:text to "<b><color=red>Flaps</color></b>".
            wait 0.25.
            set quickstatus1:text to "<b>Flaps</b>".
            if ship:status = "PRELAUNCH" or LaunchButtonIsRunning or runningprogram = "Venting Fuel.." {
                set quickstatus1:pressed to false.
            }
        }
        else {
            LogToFile("Flap control ON").
            setflaps(FWDFlapDefault, AFTFlapDefault, 1, 30).
        }
    }
    else {
        if not LandButtonIsRunning {
            LogToFile("Flap control OFF").
            setflaps(FWDFlapDefault, AFTFlapDefault, 0, 30).
        }
        else if AttitudeIsRunning {
            LogToFile("Flap control OFF").
            setflaps(FWDFlapDefault, AFTFlapDefault, 0, 30).
        }
        else if runningprogram = "After Landing" or runningprogram = "Landing" or runningprogram = "Final Approach" or runningprogram = "De-orbit & Landing" {
            set quickstatus1:pressed to true.
        }
        else {
            set quickstatus1:text to "<b>Flaps</b>".
        }
    }
}.

set quickstatus2:ontoggle to {
    parameter click.
    if click {
        LIGHTS ON.
    }
    else {
        LIGHTS OFF.
    }
}.

set quickstatus3:ontoggle to {
    parameter click.
    if click {
        GEAR ON.
    }
    else {
        GEAR OFF.
    }
}.


local enginestackhlayout to enginestack:addhlayout().
    set enginestackhlayout:style:bg to "starship_img/starship_main_square_bg".
local enginestackvlayout1 is enginestackhlayout:addvlayout().
    set enginestackvlayout1:style:vstretch to 1.
local enginestackvlayout2 is enginestackhlayout:addvlayout().
local enginestackvlayout3 is enginestackhlayout:addvlayout().
local enginestackvlayout4 is enginestackhlayout:addvlayout().
local enginestackvlayout5 is enginestackhlayout:addvlayout().
local enginestackvlayout6 is enginestackhlayout:addvlayout().
    
local engine1label1 is enginestackvlayout1:addlabel("<b> SL Raptors</b>").
    set engine1label1:style:margin:left to 5.
    set engine1label1:style:margin:top to 10.
    set engine1label1:style:width to 100.
    set engine1label1:style:fontsize to 18.
    set engine1label1:style:wordwrap to false.
    set engine1label1:style:align to "LEFT".
local engine1label2 is enginestackvlayout2:addlabel("-").
    set engine1label2:style:textcolor to grey.
    set engine1label2:style:margin:top to 10.
    set engine1label2:style:width to 40.
    set engine1label2:style:fontsize to 19.
    set engine1label2:style:wordwrap to false.
    set engine1label2:style:align to "LEFT".
local engine1label4 is enginestackvlayout4:addlabel("-").
    set engine1label4:style:textcolor to grey.
    set engine1label4:style:margin:top to 10.
    set engine1label4:style:margin:left to 20.
    set engine1label4:style:width to 40.
    set engine1label4:style:fontsize to 19.
    set engine1label4:style:wordwrap to false.
    set engine1label4:style:align to "LEFT".
local engine1label5 is enginestackvlayout5:addlabel("<b>VAC Raptors</b>").
    set engine1label5:style:margin:top to 10.
    set engine1label5:style:width to 100.
    set engine1label5:style:fontsize to 18.
    set engine1label5:style:wordwrap to false.
    set engine1label5:style:align to "LEFT".
    
local engine2label1 is enginestackvlayout1:addlabel("-").
    set engine2label1:style:textcolor to grey.
    set engine2label1:style:margin:top to 8.
    set engine2label1:style:margin:left to 10.
    set engine2label1:style:width to 100.
    set engine2label1:style:fontsize to 16.
    set engine2label1:style:wordwrap to false.
    set engine2label1:style:align to "CENTER".
    set engine2label1:style:bg to "starship_img/starship_background_white".
    set engine2label1:style:border:h to 10.
    set engine2label1:style:border:v to 10.
    set engine2label1:style:overflow:top to -1.
local engine2label2 is enginestackvlayout2:addlabel().
    set engine2label2:style:margin:top to 8.
    set engine2label2:style:bg to "starship_img/starship_background_dark_opacity0".
    set engine2label2:style:border:h to 10.
    set engine2label2:style:width to 40.
    set engine2label2:style:border:v to 10.
    set engine2label2:style:overflow:left to 110.
    set engine2label2:style:overflow:right to -50.
    set engine2label2:style:overflow:bottom to 0.
local engine2label3 is enginestackvlayout3:addlabel().
    set engine2label3:style:bg to "starship_img/starship_9engine_none_active".
    set engine2label3:style:wordwrap to false.
    set engine2label3:style:width to 70.
    set engine2label3:style:height to 48.
    set engine2label3:style:margin:top to 3.
    set engine2label3:style:margin:bottom to -20.
    set engine2label3:style:overflow:top to -5.
    set engine2label3:style:overflow:bottom to 55.
    set engine2label3:style:overflow:left to 65.
    set engine2label3:style:overflow:right to 65.
    set engine2label3:tooltip to "Visual Representation of current Engine performance".
local engine2label4 is enginestackvlayout4:addlabel().
    set engine2label4:style:margin:top to 8.
    set engine2label4:style:margin:left to 20.
    set engine2label4:style:align to "CENTER".
    set engine2label4:style:width to 40.
    set engine2label4:style:bg to "starship_img/starship_background_white".
    set engine2label4:style:border:h to 10.
    set engine2label4:style:border:v to 10.
    set engine2label4:style:overflow:left to -50.
    set engine2label4:style:overflow:right to 110.
    set engine2label4:style:overflow:bottom to -1.
local engine2label5 is enginestackvlayout5:addlabel("-").
    set engine2label5:style:textcolor to grey.
    set engine2label5:style:margin:top to 8.
    set engine2label5:style:width to 100.
    set engine2label5:style:fontsize to 16.
    set engine2label5:style:wordwrap to false.
    set engine2label5:style:align to "CENTER".
    set engine2label5:style:bg to "starship_img/starship_background_dark_opacity0".
    set engine2label5:style:border:h to 10.
    set engine2label5:style:border:v to 10.
    set engine2label5:style:overflow:bottom to 1.
    
local engine3label1 is enginestackvlayout1:addlabel("Pitch Gimbal").
    set engine3label1:style:margin:top to 2.
    set engine3label1:style:margin:left to 8.
    set engine3label1:style:width to 100.
    set engine3label1:style:fontsize to 19.
    set engine3label1:style:wordwrap to false.
    set engine3label1:style:align to "LEFT".
    set engine3label1:tooltip to "Thrust Vector Angle in the pitch axis".
local engine3label2 is enginestackvlayout2:addlabel("-").
    set engine3label2:style:margin:top to 2.
    set engine3label2:style:margin:left to 5.
    set engine3label2:style:fontsize to 19.
    set engine3label2:style:width to 50.
    set engine3label2:style:wordwrap to false.
    set engine3label2:style:align to "CENTER".
    set engine3label2:tooltip to "Engines pitch gimbal angle".
local engine3label4 is enginestackvlayout4:addlabel("-").
    set engine3label4:style:margin:top to 2.
    set engine3label4:style:margin:left to 0.
    set engine3label4:style:fontsize to 19.
    set engine3label4:style:width to 50.
    set engine3label4:style:wordwrap to false.
    set engine3label4:style:align to "CENTER".
    set engine3label4:tooltip to "Engines yaw gimbal angle".
local engine3label5 is enginestackvlayout5:addlabel("Yaw Gimbal").
    set engine3label5:style:margin:top to 2.
    set engine3label5:style:fontsize to 19.
    set engine3label5:style:wordwrap to false.
    set engine3label5:style:align to "LEFT".
    set engine3label5:tooltip to "Thrust Vector Angle in the yaw axis".

local enginecheckboxes is enginestackvlayout6:addvbox().
    set enginecheckboxes:style:margin:right to 0.
    set enginecheckboxes:style:vstretch to 1.
    set enginecheckboxes:style:bg to "starship_img/starship_main_square_bg".
local quickengine1 is enginecheckboxes:addcheckbox("<b>OFF</b>").
    set quickengine1:exclusive to true.
    //set quickengine1:toggle to true.
    set quickengine1:style:margin:top to 12.
    set quickengine1:style:margin:left to 10.
    set quickengine1:style:fontsize to 18.
    set quickengine1:style:width to 150.
    set quickengine1:style:height to 29.
    set quickengine1:style:overflow:right to -130.
    set quickengine1:style:overflow:left to -3.
    set quickengine1:style:overflow:top to -4.
    set quickengine1:style:overflow:bottom to -9.
    set quickengine1:tooltip to "Turn off all engines".
local quickengine2 is enginecheckboxes:addcheckbox("<b>SL Raptors</b>").
    set quickengine2:toggle to true.
    set quickengine2:style:margin:left to 10.
    set quickengine2:style:fontsize to 18.
    set quickengine2:style:width to 150.
    set quickengine2:style:height to 29.
    set quickengine2:style:overflow:right to -130.
    set quickengine2:style:overflow:left to -3.
    set quickengine2:style:overflow:top to -4.
    set quickengine2:style:overflow:bottom to -9.
    set quickengine2:tooltip to "Turn on sea-level Raptors".
local quickengine3 is enginecheckboxes:addcheckbox("<b>VAC Raptors</b>").
    set quickengine3:toggle to true.
    set quickengine3:style:margin:left to 10.
    set quickengine3:style:fontsize to 18.
    set quickengine3:style:width to 150.
    set quickengine3:style:height to 29.
    set quickengine3:style:overflow:right to -130.
    set quickengine3:style:overflow:left to -3.
    set quickengine3:style:overflow:top to -4.
    set quickengine3:style:overflow:bottom to -9.
    set quickengine3:tooltip to "Turn on vacuum Raptors".
    
set quickengine1:onclick to {
    for eng in SLEngines {if eng:hassuffix("activate") eng:shutdown.}.
    if not ShipType:contains("SN") for eng in VACEngines {if eng:hassuffix("activate") eng:shutdown.}.
    LogToFile("ALL Engines turned OFF").
    sCMNTank:shutdown.
    if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleGimbal"):SetField("gimbal limit", 0).
    if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 0).
    if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleGimbal"):SetField("gimbal limit", 0).
}.

set quickengine2:ontoggle to {
    parameter click.
    if click {
        if ship:status = "PRELAUNCH" {
            set quickengine2:text to "<b><color=red>SL Raptors</color></b>".
            wait 0.25.
            set quickengine2:text to "<b>SL Raptors</b>".
            set quickengine2:pressed to false.
        }
        else {
            set quickengine1:pressed to false.
            if not BoosterType:contains("Block3") ActivateEngines(0).
            LogToFile("SL Engines ON").
        }
    }
    else {
        if quickengine3:pressed {
            for eng in SLEngines {eng:shutdown.}.
            LogToFile("SL Engines OFF").
        }
        else {
            ShutDownAllEngines().
        }
    }
}.
    
set quickengine3:ontoggle to {
    parameter click.
    if click {
        if ship:status = "PRELAUNCH" {
            set quickengine3:text to "<b><color=red>VAC Raptors</color></b>".
            wait 0.25.
            set quickengine3:text to "<b>VAC Raptors</b>".
            set quickengine3:pressed to false.
        }
        else {
            set quickengine1:pressed to false.
            ActivateEngines(1).
            LogToFile("VAC Engines ON").
        }
    }
    else {
        if quickengine2:pressed {
            if not SHipType:contains("SN") for eng in VACEngines {eng:shutdown.}.
            LogToFile("VAC Engines OFF").
        }
        else {
            ShutDownAllEngines().
        }
    }
}.

local orbitstackhlayout to orbitstack:addhlayout().
    set orbitstackhlayout:style:bg to "starship_img/starship_main_square_bg".
local orbitstackvlayout1 is orbitstackhlayout:addvlayout().
    set orbitstackvlayout1:style:vstretch to true.
local orbitstackvlayout2 is orbitstackhlayout:addvlayout().
local orbitstackvlayout3 is orbitstackhlayout:addvlayout().
    
local orbit1label1 is orbitstackvlayout1:addlabel().
    set orbit1label1:style:wordwrap to false.
    set orbit1label1:style:margin:left to 10.
    set orbit1label1:style:margin:top to 8.
    set orbit1label1:style:fontsize to 19.
    set orbit1label1:style:width to 200.
    set orbit1label1:style:align to "LEFT".
    set orbit1label1:style:vstretch to true.
    set orbit1label1:tooltip to "Highest point in orbit (km)".
local orbit1label2 is orbitstackvlayout2:addlabel().
    set orbit1label2:style:wordwrap to false.
    set orbit1label2:style:margin:top to 8.
    set orbit1label2:style:fontsize to 19.
    set orbit1label2:style:width to 200.
    set orbit1label2:style:align to "LEFT".
    set orbit1label2:style:vstretch to true.
    set orbit1label2:tooltip to "Time to highest point in orbit".
    set orbit1label2:style:overflow:left to -245.
    set orbit1label2:style:overflow:right to 145.
    set orbit1label2:style:overflow:top to 0.
    set orbit1label2:style:overflow:bottom to 60.
local orbit1label3 is orbitstackvlayout3:addlabel().
    set orbit1label3:style:wordwrap to false.
    set orbit1label3:style:margin:top to 8.
    set orbit1label3:style:fontsize to 19.
    set orbit1label3:style:align to "LEFT".
    set orbit1label3:style:vstretch to true.
    set orbit1label3:style:width to 125.
    set orbit1label3:style:height to 25.
    set orbit1label3:style:overflow:right to -100.
    set orbit1label3:tooltip to "No Maneuver Node = Grey / Maneuver Node = Magenta".
    
local orbit2label1 is orbitstackvlayout1:addlabel().
    set orbit2label1:style:wordwrap to false.
    set orbit2label1:style:margin:left to 10.
    set orbit2label1:style:width to 200.
    set orbit2label1:style:vstretch to true.
    set orbit2label1:style:fontsize to 19.
    set orbit2label1:style:align to "LEFT".
    set orbit2label1:tooltip to "Lowest point in orbit (km). <0 = Below the surface".
local orbit2label2 is orbitstackvlayout2:addlabel().
    set orbit2label2:style:vstretch to true.
    set orbit2label2:style:wordwrap to false.
    set orbit2label2:style:fontsize to 19.
    set orbit2label2:style:width to 200.
    set orbit2label2:style:align to "LEFT".
    set orbit2label2:tooltip to "Time to lowest point in orbit".
local orbit2label3 is orbitstackvlayout3:addlabel().
    set orbit2label3:style:vstretch to true.
    set orbit2label3:style:wordwrap to false.
    set orbit2label3:style:fontsize to 19.
    set orbit2label3:style:width to 125.
    set orbit2label3:style:align to "LEFT".
    set orbit2label3:tooltip to "Required Delta-V for Maneuver".
    
local orbit3label1 is orbitstackvlayout1:addlabel().
    set orbit3label1:style:margin:left to 10.
    set orbit3label1:style:margin:bottom to 9.
    set orbit3label1:style:wordwrap to false.
    set orbit3label1:style:width to 200.
    set orbit3label1:style:vstretch to true.
    set orbit3label1:style:fontsize to 19.
    set orbit3label1:style:align to "LEFT".
    set orbit3label1:tooltip to "Time it takes for 1 full orbit".
local orbit3label2 is orbitstackvlayout2:addlabel().
    set orbit3label2:style:margin:bottom to 9.
    set orbit3label2:style:wordwrap to false.
    set orbit3label2:style:vstretch to true.
    set orbit3label2:style:fontsize to 19.
    set orbit3label2:style:width to 200.
    set orbit3label2:style:align to "LEFT".
    set orbit3label2:tooltip to "Angle between the reference plane and the orbital plane".
local orbit3label3 is orbitstackvlayout3:addlabel().
    set orbit3label3:style:margin:bottom to 9.
    set orbit3label3:style:wordwrap to false.
    set orbit3label3:style:vstretch to true.
    set orbit3label3:style:fontsize to 19.
    set orbit3label3:style:align to "LEFT".
    set orbit3label3:style:width to 125.
    set orbit3label3:style:height to 25.
    set orbit3label3:style:overflow:right to -100.
    set orbit3label3:tooltip to "Navigational Capability: GPS (Satellite), IRS (Inertial) or CBN (Celestial)".
    

local crewstackhlayout to crewstack:addhlayout().
    set crewstackhlayout:style:bg to "starship_img/starship_main_square_bg".
local crewstackvlayout1 is crewstackhlayout:addvlayout().
    set crewstackvlayout1:style:vstretch to true.
local crewstackvlayout2 is crewstackhlayout:addvlayout().
local crewstackvlayout3 is crewstackhlayout:addvlayout().
local crewstackvlayout4 is crewstackhlayout:addvlayout().
local crewstackvlayout5 is crewstackhlayout:addvlayout().
local crewstackvlayout6 is crewstackhlayout:addvlayout().

local crew1label1 is crewstackvlayout1:addlabel().
    set crew1label1:style:wordwrap to false.
    set crew1label1:style:margin:top to 0.
    set crew1label1:style:margin:left to 20.
    set crew1label1:style:fontsize to 19.
    set crew1label1:style:width to 80.
    set crew1label1:style:height to 25.
    set crew1label1:style:align to "LEFT".
    set crew1label1:style:overflow:top to -10.
    set crew1label1:style:overflow:bottom to 70.
    set crew1label1:tooltip to "Experience Level".
local crew1label2 is crewstackvlayout2:addlabel().
    set crew1label2:style:wordwrap to false.
    set crew1label2:style:margin:top to 0.
    set crew1label2:style:fontsize to 19.
    set crew1label2:style:width to 80.
    set crew1label2:style:height to 25.
    set crew1label2:style:align to "LEFT".
    set crew1label2:style:overflow:top to -10.
    set crew1label2:style:overflow:bottom to 70.
    set crew1label2:tooltip to "Experience Level".
local crew1label3 is crewstackvlayout3:addlabel().
    set crew1label3:style:wordwrap to false.
    set crew1label3:style:margin:top to 0.
    set crew1label3:style:fontsize to 19.
    set crew1label3:style:align to "LEFT".
    set crew1label3:style:width to 80.
    set crew1label3:style:height to 25.
    set crew1label3:style:overflow:top to -10.
    set crew1label3:style:overflow:bottom to 70.
    set crew1label3:tooltip to "Experience Level".
local crew1label4 is crewstackvlayout4:addlabel().
    set crew1label4:style:wordwrap to false.
    set crew1label4:style:margin:top to 0.
    set crew1label4:style:fontsize to 19.
    set crew1label4:style:align to "LEFT".
    set crew1label4:style:width to 80.
    set crew1label4:style:height to 25.
    set crew1label4:style:overflow:top to -10.
    set crew1label4:style:overflow:bottom to 70.
    set crew1label4:tooltip to "Experience Level".
local crew1label5 is crewstackvlayout5:addlabel().
    set crew1label5:style:wordwrap to false.
    set crew1label5:style:margin:top to 0.
    set crew1label5:style:fontsize to 19.
    set crew1label5:style:align to "LEFT".
    set crew1label5:style:width to 80.
    set crew1label5:style:height to 25.
    set crew1label5:style:overflow:top to -10.
    set crew1label5:style:overflow:bottom to 70.
    set crew1label5:tooltip to "Experience Level".
local crew1label6 is crewstackvlayout6:addlabel().
    set crew1label6:style:wordwrap to false.
    set crew1label6:style:margin:top to 0.
    set crew1label6:style:fontsize to 19.
    set crew1label6:style:align to "LEFT".
    set crew1label6:style:width to 80.
    set crew1label6:style:height to 25.
    set crew1label6:style:overflow:top to -10.
    set crew1label6:style:overflow:bottom to 70.
    set crew1label6:tooltip to "Experience Level".

local crew2label1 is crewstackvlayout1:addlabel().
    set crew2label1:style:wordwrap to false.
    set crew2label1:style:margin:left to 20.
    set crew2label1:style:fontsize to 22.
    set crew2label1:style:align to "CENTER".
    set crew2label1:style:textcolor to grey.
    set crew2label1:style:width to 80.
    set crew2label1:style:height to 49.
    set crew2label1:style:overflow:top to 25.
    set crew2label1:style:overflow:bottom to -54.
    set crew2label1:style:overflow:left to -10.
    set crew2label1:style:overflow:right to -10.
    set crew2label1:tooltip to "Crew Member 1".
local crew2label2 is crewstackvlayout2:addlabel().
    set crew2label2:style:wordwrap to false.
    set crew2label2:style:fontsize to 22.
    set crew2label2:style:align to "CENTER".
    set crew2label2:style:textcolor to grey.
    set crew2label2:style:width to 80.
    set crew2label2:style:height to 49.
    set crew2label2:style:overflow:top to 25.
    set crew2label2:style:overflow:bottom to -54.
    set crew2label2:style:overflow:left to -10.
    set crew2label2:style:overflow:right to -10.
    set crew2label2:tooltip to "Crew Member 2".
local crew2label3 is crewstackvlayout3:addlabel().
    set crew2label3:style:wordwrap to false.
    set crew2label3:style:fontsize to 22.
    set crew2label3:style:align to "CENTER".
    set crew2label3:style:textcolor to grey.
    set crew2label3:style:width to 80.
    set crew2label3:style:height to 49.
    set crew2label3:style:overflow:top to 25.
    set crew2label3:style:overflow:bottom to -54.
    set crew2label3:style:overflow:left to -10.
    set crew2label3:style:overflow:right to -10.
    set crew2label3:tooltip to "Crew Member 3".
local crew2label4 is crewstackvlayout4:addlabel().
    set crew2label4:style:wordwrap to false.
    set crew2label4:style:fontsize to 22.
    set crew2label4:style:align to "CENTER".
    set crew2label4:style:textcolor to grey.
    set crew2label4:style:width to 80.
    set crew2label4:style:height to 49.
    set crew2label4:style:overflow:top to 25.
    set crew2label4:style:overflow:bottom to -54.
    set crew2label4:style:overflow:left to -10.
    set crew2label4:style:overflow:right to -10.
    set crew2label4:tooltip to "Crew Member 4".
local crew2label5 is crewstackvlayout5:addlabel().
    set crew2label5:style:wordwrap to false.
    set crew2label5:style:fontsize to 22.
    set crew2label5:style:align to "CENTER".
    set crew2label5:style:textcolor to grey.
    set crew2label5:style:width to 80.
    set crew2label5:style:height to 49.
    set crew2label5:style:overflow:top to 25.
    set crew2label5:style:overflow:bottom to -54.
    set crew2label5:style:overflow:left to -10.
    set crew2label5:style:overflow:right to -10.
    set crew2label5:tooltip to "Crew Member 5".
local crew2label6 is crewstackvlayout6:addlabel().
    set crew2label6:style:wordwrap to false.
    set crew2label6:style:fontsize to 22.
    set crew2label6:style:align to "CENTER".
    set crew2label6:style:textcolor to grey.
    set crew2label6:style:width to 80.
    set crew2label6:style:height to 49.
    set crew2label6:style:overflow:top to 25.
    set crew2label6:style:overflow:bottom to -54.
    set crew2label6:style:overflow:left to -10.
    set crew2label6:style:overflow:right to -10.
    set crew2label6:tooltip to "Crew Member 6".

local crew3label1 is crewstackvlayout1:addlabel().
    set crew3label1:style:margin:top to 5.
    set crew3label1:style:margin:left to 20.
    set crew3label1:style:wordwrap to false.
    set crew3label1:style:fontsize to 18.
    set crew3label1:style:align to "CENTER".
    set crew3label1:style:width to 80.
    set crew3label1:style:height to 30.
    set crew3label1:style:overflow:top to 20.
    set crew3label1:style:overflow:bottom to -20.
    set crew3label1:style:overflow:left to 15.
    set crew3label1:style:overflow:right to -65.
    set crew3label1:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label2 is crewstackvlayout2:addlabel().
    set crew3label2:style:margin:top to 5.
    set crew3label2:style:wordwrap to false.
    set crew3label2:style:fontsize to 18.
    set crew3label2:style:align to "CENTER".
    set crew3label2:style:width to 80.
    set crew3label2:style:height to 30.
    set crew3label2:style:overflow:top to 20.
    set crew3label2:style:overflow:bottom to -20.
    set crew3label2:style:overflow:left to 15.
    set crew3label2:style:overflow:right to -65.
    set crew3label2:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label3 is crewstackvlayout3:addlabel().
    set crew3label3:style:margin:top to 5.
    set crew3label3:style:wordwrap to false.
    set crew3label3:style:fontsize to 18.
    set crew3label3:style:align to "CENTER".
    set crew3label3:style:width to 80.
    set crew3label3:style:height to 30.
    set crew3label3:style:overflow:top to 20.
    set crew3label3:style:overflow:bottom to -20.
    set crew3label3:style:overflow:left to 15.
    set crew3label3:style:overflow:right to -65.
    set crew3label3:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label4 is crewstackvlayout4:addlabel().
    set crew3label4:style:margin:top to 5.
    set crew3label4:style:wordwrap to false.
    set crew3label4:style:fontsize to 18.
    set crew3label4:style:align to "CENTER".
    set crew3label4:style:width to 80.
    set crew3label4:style:height to 30.
    set crew3label4:style:overflow:top to 20.
    set crew3label4:style:overflow:bottom to -20.
    set crew3label4:style:overflow:left to 15.
    set crew3label4:style:overflow:right to -65.
    set crew3label4:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label5 is crewstackvlayout5:addlabel().
    set crew3label5:style:margin:top to 5.
    set crew3label5:style:wordwrap to false.
    set crew3label5:style:fontsize to 18.
    set crew3label5:style:align to "CENTER".
    set crew3label5:style:width to 80.
    set crew3label5:style:height to 30.
    set crew3label5:style:overflow:top to 20.
    set crew3label5:style:overflow:bottom to -20.
    set crew3label5:style:overflow:left to 15.
    set crew3label5:style:overflow:right to -65.
    set crew3label5:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label6 is crewstackvlayout6:addlabel().
    set crew3label6:style:margin:top to 5.
    set crew3label6:style:wordwrap to false.
    set crew3label6:style:fontsize to 18.
    set crew3label6:style:align to "CENTER".
    set crew3label6:style:width to 80.
    set crew3label6:style:height to 30.
    set crew3label6:style:overflow:top to 20.
    set crew3label6:style:overflow:bottom to -20.
    set crew3label6:style:overflow:left to 15.
    set crew3label6:style:overflow:right to -65.
    set crew3label6:tooltip to "Name & Role (Pilot, Engineer or Scientist)".

local crew1label7 is crewstackvlayout1:addlabel().
    set crew1label7:style:wordwrap to false.
    set crew1label7:style:margin:top to 0.
    set crew1label7:style:margin:left to 20.
    set crew1label7:style:fontsize to 19.
    set crew1label7:style:width to 80.
    set crew1label7:style:height to 25.
    set crew1label7:style:align to "LEFT".
    set crew1label7:style:overflow:top to -10.
    set crew1label7:style:overflow:bottom to 70.
    set crew1label7:tooltip to "Experience Level".
local crew1label8 is crewstackvlayout2:addlabel().
    set crew1label8:style:wordwrap to false.
    set crew1label8:style:margin:top to 0.
    set crew1label8:style:fontsize to 19.
    set crew1label8:style:width to 80.
    set crew1label8:style:height to 25.
    set crew1label8:style:align to "LEFT".
    set crew1label8:style:overflow:top to -10.
    set crew1label8:style:overflow:bottom to 70.
    set crew1label8:tooltip to "Experience Level".
local crew1label9 is crewstackvlayout3:addlabel().
    set crew1label9:style:wordwrap to false.
    set crew1label9:style:margin:top to 0.
    set crew1label9:style:fontsize to 19.
    set crew1label9:style:width to 80.
    set crew1label9:style:height to 25.
    set crew1label9:style:align to "LEFT".
    set crew1label9:style:overflow:top to -10.
    set crew1label9:style:overflow:bottom to 70.
    set crew1label9:tooltip to "Experience Level".
local crew1label10 is crewstackvlayout4:addlabel().
    set crew1label10:style:wordwrap to false.
    set crew1label10:style:margin:top to 0.
    set crew1label10:style:fontsize to 19.
    set crew1label10:style:width to 80.
    set crew1label10:style:height to 25.
    set crew1label10:style:align to "LEFT".
    set crew1label10:style:overflow:top to -10.
    set crew1label10:style:overflow:bottom to 70.
    set crew1label10:tooltip to "Experience Level".
local crew2label7 is crewstackvlayout1:addlabel().
    set crew2label7:style:wordwrap to false.
    set crew2label7:style:margin:left to 20.
    set crew2label7:style:fontsize to 22.
    set crew2label7:style:align to "CENTER".
    set crew2label7:style:textcolor to grey.
    set crew2label7:style:width to 80.
    set crew2label7:style:height to 49.
    set crew2label7:style:overflow:top to 25.
    set crew2label7:style:overflow:bottom to -54.
    set crew2label7:style:overflow:left to -10.
    set crew2label7:style:overflow:right to -10.
    set crew2label7:tooltip to "Crew Member 7".
local crew2label8 is crewstackvlayout2:addlabel().
    set crew2label8:style:wordwrap to false.
    set crew2label8:style:fontsize to 22.
    set crew2label8:style:align to "CENTER".
    set crew2label8:style:textcolor to grey.
    set crew2label8:style:width to 80.
    set crew2label8:style:height to 49.
    set crew2label8:style:overflow:top to 25.
    set crew2label8:style:overflow:bottom to -54.
    set crew2label8:style:overflow:left to -10.
    set crew2label8:style:overflow:right to -10.
    set crew2label8:tooltip to "Crew Member 8".
local crew2label9 is crewstackvlayout3:addlabel().
    set crew2label9:style:wordwrap to false.
    set crew2label9:style:fontsize to 22.
    set crew2label9:style:align to "CENTER".
    set crew2label9:style:textcolor to grey.
    set crew2label9:style:width to 80.
    set crew2label9:style:height to 49.
    set crew2label9:style:overflow:top to 25.
    set crew2label9:style:overflow:bottom to -54.
    set crew2label9:style:overflow:left to -10.
    set crew2label9:style:overflow:right to -10.
    set crew2label9:tooltip to "Crew Member 9".
local crew2label10 is crewstackvlayout4:addlabel().
    set crew2label10:style:wordwrap to false.
    set crew2label10:style:fontsize to 22.
    set crew2label10:style:align to "CENTER".
    set crew2label10:style:textcolor to grey.
    set crew2label10:style:width to 80.
    set crew2label10:style:height to 49.
    set crew2label10:style:overflow:top to 25.
    set crew2label10:style:overflow:bottom to -54.
    set crew2label10:style:overflow:left to -10.
    set crew2label10:style:overflow:right to -10.
    set crew2label10:tooltip to "Crew Member 10".
local crew3label7 is crewstackvlayout1:addlabel().
    set crew3label7:style:margin:top to 5.
    set crew3label7:style:margin:left to 20.
    set crew3label7:style:wordwrap to false.
    set crew3label7:style:fontsize to 18.
    set crew3label7:style:align to "CENTER".
    set crew3label7:style:width to 80.
    set crew3label7:style:height to 30.
    set crew3label7:style:overflow:top to 20.
    set crew3label7:style:overflow:bottom to -20.
    set crew3label7:style:overflow:left to 15.
    set crew3label7:style:overflow:right to -65.
    set crew3label7:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label8 is crewstackvlayout2:addlabel().
    set crew3label8:style:margin:top to 5.
    set crew3label8:style:wordwrap to false.
    set crew3label8:style:fontsize to 18.
    set crew3label8:style:align to "CENTER".
    set crew3label8:style:width to 80.
    set crew3label8:style:height to 30.
    set crew3label8:style:overflow:top to 20.
    set crew3label8:style:overflow:bottom to -20.
    set crew3label8:style:overflow:left to 15.
    set crew3label8:style:overflow:right to -65.
    set crew3label8:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label9 is crewstackvlayout3:addlabel().
    set crew3label9:style:margin:top to 5.
    set crew3label9:style:wordwrap to false.
    set crew3label9:style:fontsize to 18.
    set crew3label9:style:align to "CENTER".
    set crew3label9:style:width to 80.
    set crew3label9:style:height to 30.
    set crew3label9:style:overflow:top to 20.
    set crew3label9:style:overflow:bottom to -20.
    set crew3label9:style:overflow:left to 15.
    set crew3label9:style:overflow:right to -65.
    set crew3label9:tooltip to "Name & Role (Pilot, Engineer or Scientist)".
local crew3label10 is crewstackvlayout4:addlabel().
    set crew3label10:style:margin:top to 5.
    set crew3label10:style:wordwrap to false.
    set crew3label10:style:fontsize to 18.
    set crew3label10:style:align to "CENTER".
    set crew3label10:style:width to 80.
    set crew3label10:style:height to 30.
    set crew3label10:style:overflow:top to 20.
    set crew3label10:style:overflow:bottom to -20.
    set crew3label10:style:overflow:left to 15.
    set crew3label10:style:overflow:right to -65.
    set crew3label10:tooltip to "Name & Role (Pilot, Engineer or Scientist)".

local crewlabel1 is crewstackvlayout5:addlabel("<b>ECLSS</b>").
    set crewlabel1:style:fontsize to 18.
    set crewlabel1:style:margin:top to 15.
    set crewlabel1:style:width to 60.
    set crewlabel1:style:bg to "starship_img/starship_background_dark".
    set crewlabel1:style:overflow:left to 10.
    set crewlabel1:style:overflow:top to 5.
    set crewlabel1:style:overflow:right to 126.
    set crewlabel1:style:overflow:bottom to 75.
    set crewlabel1:style:border:h to 10.
    set crewlabel1:style:border:v to 10.
    set crewlabel1:style:wordwrap to false.
    set crewlabel1:tooltip to "Environmental Control and Life Support System".
local crewlabel2 is crewstackvlayout5:addlabel("<b>P:  <color=green>99.2 kPa</color></b>").
    set crewlabel2:style:fontsize to 13.
    set crewlabel2:style:width to 60.
    set crewlabel2:style:margin:top to 15.
    set crewlabel2:style:wordwrap to false.
    set crewlabel2:tooltip to "Cabin Pressure. Normal: 96.5 kPa - 102.7 kPa".
local crewlabel3 is crewstackvlayout5:addlabel("<b>T:   <color=green>22.3°c</color></b>").
    set crewlabel3:style:fontsize to 13.
    set crewlabel3:style:width to 60.
    set crewlabel3:style:margin:top to 6.
    set crewlabel3:style:wordwrap to false.
    set crewlabel3:tooltip to "Cabin Temperature. Normal: 18.3°c - 26.7°c".
local crewlabel4 is crewstackvlayout6:addlabel("<size=14>3/3 running</size>").
    set crewlabel4:style:fontsize to 18.
    set crewlabel4:style:width to 60.
    set crewlabel4:style:wordwrap to false.
    set crewlabel4:style:margin:top to 15.
    set crewlabel4:style:overflow:left to 30.
    set crewlabel4:style:overflow:right to -70.
    set crewlabel4:style:bg to "starship_img/eclss".
    set crewlabel4:tooltip to "All Environmental Control Systems functioning properly".
local crewlabel5 is crewstackvlayout6:addlabel("<b>AQM:  <color=green>OK</color></b>").
    set crewlabel5:style:fontsize to 13.
    set crewlabel5:style:width to 60.
    set crewlabel5:style:margin:top to 15.
    set crewlabel5:style:wordwrap to false.
    set crewlabel5:tooltip to "Air Quality Monitor".
local crewlabel6 is crewstackvlayout6:addlabel().
    set crewlabel6:style:fontsize to 13.
    set crewlabel6:style:width to 60.
    set crewlabel6:style:margin:top to 6.
    set crewlabel6:style:overflow:left to -5.
    set crewlabel6:style:overflow:right to -5.
    set crewlabel6:tooltip to "Circulation Fan running".

local towerstackhlayout is towerstack:addhlayout().
    set towerstackhlayout:style:bg to "starship_img/starship_main_square_bg".
local towerstackvlayout1 is towerstackhlayout:addvlayout().
local towerstackvlayout2 is towerstackhlayout:addvlayout().
local towerstackvlayout3 is towerstackhlayout:addvlayout().
local towerstackvlayout4 is towerstackhlayout:addvlayout().
local towerstackvlayout5 is towerstackhlayout:addvlayout().
local towerstackvlayout6 is towerstackhlayout:addvlayout().
local towerstackhlayout2 is towerstackhlayout:addhlayout().
    set towerstackhlayout2:style:margin:right to 0.
    set towerstackhlayout2:style:vstretch to 1.
    set towerstackhlayout2:style:bg to "starship_img/starship_main_square_bg".
local towerstackvlayout7 is towerstackhlayout2:addvlayout().
local towerstackvlayout8 is towerstackhlayout2:addvlayout().
local towerstackvlayout9 is towerstackhlayout2:addvlayout().
local towerstackvlayout10 is towerstackhlayout2:addvlayout().
local towerstackvlayout11 is towerstackhlayout2:addvlayout().
local towerstackvlayout12 is towerstackhlayout2:addvlayout().
local towerstackvlayout13 is towerstackhlayout2:addvlayout().


local tower1label2 is towerstackvlayout1:addlabel("<b>ROT</b>").
    set tower1label2:style:wordwrap to false.
    set tower1label2:style:vstretch to true.
    set tower1label2:style:fontsize to 16.
    set tower1label2:style:align to "LEFT".
    set tower1label2:style:width to 35.
    set tower1label2:tooltip to "Mechazilla Arm Rotation".
local tower1label3 is towerstackvlayout1:addlabel("<b>ANG</b>").
    set tower1label3:style:wordwrap to false.
    set tower1label3:style:vstretch to true.
    set tower1label3:style:fontsize to 16.
    set tower1label3:style:align to "LEFT".
    set tower1label3:style:width to 35.
    set tower1label3:tooltip to "Mechazilla Arm Open Angle".
local tower1label4 is towerstackvlayout1:addlabel("<b>HGT</b>").
    set tower1label4:style:wordwrap to false.
    set tower1label4:style:vstretch to true.
    set tower1label4:style:fontsize to 16.
    set tower1label4:style:align to "LEFT".
    set tower1label4:style:width to 35.
    set tower1label4:tooltip to "Mechazilla Arm Height".

local tower2button2 is towerstackvlayout2:addbutton("<b><<</b>").
    set tower2button2:style:margin:top to 8.
    set tower2button2:style:margin:left to 0.
    set tower2button2:style:width to 35.
    set tower2button2:style:height to 25.
    set tower2button2:style:fontsize to 20.
local tower2button3 is towerstackvlayout2:addbutton("<b><<</b>").
    set tower2button3:style:margin:top to 12.
    set tower2button3:style:margin:left to 0.
    set tower2button3:style:width to 35.
    set tower2button3:style:height to 25.
    set tower2button3:style:fontsize to 20.
local tower2button4 is towerstackvlayout2:addbutton("<b>vv</b>").
    set tower2button4:style:margin:top to 12.
    set tower2button4:style:margin:left to 0.
    set tower2button4:style:width to 35.
    set tower2button4:style:height to 25.
    set tower2button4:style:fontsize to 20.

local tower3button2 is towerstackvlayout3:addbutton("<b><</b>").
    set tower3button2:style:margin:top to 8.
    set tower3button2:style:margin:left to 0.
    set tower3button2:style:width to 25.
    set tower3button2:style:height to 25.
    set tower3button2:style:fontsize to 20.
local tower3button3 is towerstackvlayout3:addbutton("<b><</b>").
    set tower3button3:style:margin:top to 12.
    set tower3button3:style:margin:left to 0.
    set tower3button3:style:width to 25.
    set tower3button3:style:height to 25.
    set tower3button3:style:fontsize to 20.
local tower3button4 is towerstackvlayout3:addbutton("<b>v</b>").
    set tower3button4:style:margin:top to 12.
    set tower3button4:style:margin:left to 0.
    set tower3button4:style:width to 25.
    set tower3button4:style:height to 25.
    set tower3button4:style:fontsize to 20.

local tower4label2 is towerstackvlayout4:addlabel("<b>0*</b>").
    set tower4label2:style:wordwrap to false.
    set tower4label2:style:vstretch to true.
    set tower4label2:style:fontsize to 16.
    set tower4label2:style:align to "CENTER".
    set tower4label2:style:width to 50.
    set tower4label2:tooltip to "Mechazilla Current/Desired Rotation".
local tower4label3 is towerstackvlayout4:addlabel("<b>0*</b>").
    set tower4label3:style:wordwrap to false.
    set tower4label3:style:vstretch to true.
    set tower4label3:style:fontsize to 16.
    set tower4label3:style:align to "CENTER".
    set tower4label3:style:width to 50.
    set tower4label3:tooltip to "Mechazilla Current/Desired Arm Open Angle".
local tower4label4 is towerstackvlayout4:addlabel("<b>0*</b>").
    set tower4label4:style:wordwrap to false.
    set tower4label4:style:vstretch to true.
    if RSS {
        set tower4label4:style:fontsize to 11.
    }
    else {
        set tower4label4:style:fontsize to 14.
    }
    set tower4label4:style:align to "CENTER".
    set tower4label4:style:width to 50.
    set tower4label4:tooltip to "Mechazilla Current/Desired Height".

local tower5button2 is towerstackvlayout5:addbutton("<b>></b>").
    set tower5button2:style:margin:top to 8.
    set tower5button2:style:margin:left to 0.
    set tower5button2:style:width to 25.
    set tower5button2:style:height to 25.
    set tower5button2:style:fontsize to 20.
local tower5button3 is towerstackvlayout5:addbutton("<b>></b>").
    set tower5button3:style:margin:top to 12.
    set tower5button3:style:margin:left to 0.
    set tower5button3:style:width to 25.
    set tower5button3:style:height to 25.
    set tower5button3:style:fontsize to 20.
local tower5button4 is towerstackvlayout5:addbutton("<b>^</b>").
    set tower5button4:style:margin:top to 12.
    set tower5button4:style:margin:left to 0.
    set tower5button4:style:width to 25.
    set tower5button4:style:height to 25.
    set tower5button4:style:fontsize to 20.

local tower6button2 is towerstackvlayout6:addbutton("<b>>></b>").
    set tower6button2:style:margin:top to 8.
    set tower6button2:style:margin:left to 0.
    set tower6button2:style:width to 35.
    set tower6button2:style:height to 25.
    set tower6button2:style:fontsize to 20.
local tower6button3 is towerstackvlayout6:addbutton("<b>>></b>").
    set tower6button3:style:margin:top to 12.
    set tower6button3:style:margin:left to 0.
    set tower6button3:style:width to 35.
    set tower6button3:style:height to 25.
    set tower6button3:style:fontsize to 20.
local tower6button4 is towerstackvlayout6:addbutton("<b>^^</b>").
    set tower6button4:style:margin:top to 12.
    set tower6button4:style:margin:left to 0.
    set tower6button4:style:width to 35.
    set tower6button4:style:height to 25.
    set tower6button4:style:fontsize to 20.

local tower7label2 is towerstackvlayout7:addlabel("<b>PUSH</b>").
    set tower7label2:style:wordwrap to false.
    set tower7label2:style:vstretch to true.
    set tower7label2:style:fontsize to 16.
    set tower7label2:style:align to "LEFT".
    set tower7label2:style:width to 45.
    set tower7label2:tooltip to "Mechazilla Pusher Controls".
local tower7label3 is towerstackvlayout7:addlabel("<b>STAB</b>").
    set tower7label3:style:wordwrap to false.
    set tower7label3:style:vstretch to true.
    set tower7label3:style:fontsize to 16.
    set tower7label3:style:align to "LEFT".
    set tower7label3:style:width to 45.
    set tower7label3:tooltip to "Mechazilla Stabilizer Controls".
local tower7label4 is towerstackvlayout7:addlabel("<b>OTHR</b>").
    set tower7label4:style:wordwrap to false.
    set tower7label4:style:vstretch to true.
    set tower7label4:style:fontsize to 16.
    set tower7label4:style:align to "LEFT".
    set tower7label4:style:width to 45.
    set tower7label4:tooltip to "Additional Orbital Launch Mount Controls".
    set tower7label4:style:bg to "starship_img/tower_page_background".
    set tower7label4:style:overflow:top to 35.
    set tower7label4:style:overflow:bottom to 3.
    set tower7label4:style:overflow:right to 110.
    set tower7label4:style:overflow:left to -100.

local tower8button2 is towerstackvlayout8:addbutton("<b>BO</b>").
    set tower8button2:style:margin:top to 8.
    set tower8button2:style:margin:left to 0.
    set tower8button2:style:width to 35.
    set tower8button2:style:height to 25.
    set tower8button2:style:fontsize to 12.
    set tower8button2:tooltip to "Mechazilla Pushers Setting for carrying a Booster. <color=red><b>DO NOT USE FOR SHIP</b></color>".

local tower9button2 is towerstackvlayout9:addbutton("<b>SHIP</b>").
    set tower9button2:style:margin:top to 8.
    set tower9button2:style:margin:left to 0.
    set tower9button2:style:width to 35.
    set tower9button2:style:height to 25.
    set tower9button2:style:fontsize to 12.
    set tower9button2:tooltip to "Mechazilla Pushers Setting for carrying a Ship".

local tower10button2 is towerstackvlayout10:addbutton("<b>OPEN</b>").
    set tower10button2:style:margin:top to 8.
    set tower10button2:style:margin:left to 0.
    set tower10button2:style:width to 50.
    set tower10button2:style:height to 25.
    set tower10button2:style:fontsize to 12.
    set tower10button2:tooltip to "Mechazilla Pushers Open Setting".

local tower11button2 is towerstackvlayout11:addbutton("<b><</b>").
    set tower11button2:style:margin:top to 8.
    set tower11button2:style:margin:left to 0.
    set tower11button2:style:width to 50.
    set tower11button2:style:height to 25.
    set tower11button2:style:fontsize to 15.
    set tower11button2:tooltip to "Move Ship Closer to Tower".
local tower11button3 is towerstackvlayout11:addbutton("<b>STOW</b>").
    set tower11button3:style:margin:top to 12.
    set tower11button3:style:margin:left to 0.
    set tower11button3:style:width to 50.
    set tower11button3:style:height to 25.
    set tower11button3:style:fontsize to 12.
    set tower11button3:tooltip to "Disengage Mechazilla Stabilizers".
local tower11button4 is towerstackvlayout11:addbutton("<b>FUEL</b>").
    set tower11button4:style:margin:top to 12.
    set tower11button4:style:margin:left to 0.
    set tower11button4:style:width to 50.
    set tower11button4:style:height to 25.
    set tower11button4:style:align to "CENTER".
    set tower11button4:style:fontsize to 14.
    set tower11button4:tooltip to "Toggle Refueling".

local tower12label2 is towerstackvlayout12:addlabel("<b>0*</b>").
    set tower12label2:style:wordwrap to false.
    set tower12label2:style:vstretch to true.
    set tower12label2:style:fontsize to 15.
    set tower12label2:style:align to "CENTER".
    set tower12label2:style:width to 65.
    set tower12label2:tooltip to "Mechazilla Pushers current/desired FWD/AFT movement".
local tower12label3 is towerstackvlayout12:addlabel("<b>0*</b>").
    set tower12label3:style:wordwrap to false.
    set tower12label3:style:vstretch to true.
    set tower12label3:style:fontsize to 14.
    set tower12label3:style:align to "CENTER".
    set tower12label3:style:width to 65.
    set tower12label3:tooltip to "Mechazilla Stabilizers Status".
local tower12label4 is towerstackvlayout12:addlabel("<b></b>").
    set tower12label4:style:wordwrap to false.
    set tower12label4:style:vstretch to true.
    set tower12label4:style:fontsize to 14.
    set tower12label4:style:align to "CENTER".
    set tower12label4:style:width to 65.

local tower13button2 is towerstackvlayout13:addbutton("<b>></b>").
    set tower13button2:style:margin:top to 8.
    set tower13button2:style:margin:left to 0.
    set tower13button2:style:width to 50.
    set tower13button2:style:height to 25.
    set tower13button2:style:fontsize to 15.
    set tower13button2:tooltip to "Move Ship further away from Tower".
local tower13button3 is towerstackvlayout13:addbutton("<b>ACT.</b>").
    set tower13button3:style:margin:top to 12.
    set tower13button3:style:margin:left to 0.
    set tower13button3:style:width to 50.
    set tower13button3:style:height to 25.
    set tower13button3:style:fontsize to 12.
    set tower13button3:tooltip to "Engage Mechazilla Stabilizers".
local tower13button4 is towerstackvlayout13:addbutton("<b><color=red>STOP!</color></b>").
    set tower13button4:style:margin:top to 12.
    set tower13button4:style:margin:left to 0.
    set tower13button4:style:width to 50.
    set tower13button4:style:height to 25.
    set tower13button4:style:align to "CENTER".
    set tower13button4:style:fontsize to 14.
    set tower13button4:tooltip to "Activate EMERGENCY STOP! Stops all tower movement..".

set tower2button2:onclick to {
    if towerrot = -52 {}
    else {
        if towerrot > 8 {
            set towerrot to 8.
        }
        else {
            set towerrot to - 52.
        }
        if OnOrbitalMount {
            if towerang = 0 {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
        else {
            if towerang = 0 {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
    }
}.

set tower3button2:onclick to {
    if towerrot = -52 {}
    else {
        set towerrot to towerrot - 1.
        if OnOrbitalMount {
            if towerang = 0 {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
        else {
            if towerang = 0 {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
    }
}.

set tower5button2:onclick to {
    if towerrot = 52 {}
    else {
        set towerrot to towerrot + 1.
        if OnOrbitalMount {
            if towerang = 0 {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
        else {
            if towerang = 0 {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
    }
}.

set tower6button2:onclick to {
    if towerrot = 52 {}
    else {
        if towerrot < 8 {
            set towerrot to 8.
        }
        else {
            set towerrot to 52.
        }
        if OnOrbitalMount {
            if towerang = 0 {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
        else {
            if towerang = 0 {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
            }
        }
    }
}.


set tower2button3:onclick to {
    if towerang = 5 {
        set towerang to 0.
        if OnOrbitalMount {
            sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
        }
        else {
            sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",false")).
        }
    }
    else if towerang = 0 {}
    else {
        set towerang to 5.
        if OnOrbitalMount {
            sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
        else {
            sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
    }
}.

set tower3button3:onclick to {
    if towerang = 0 {}
    else if towerang = 5 {}
    else {
        set towerang to towerang - 1.
        if OnOrbitalMount {
            sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
        else {
            sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
    }
}.

set tower5button3:onclick to {
    if towerang = 0 {
        set towerang to 4.
    }
    if towerang = 95 {}
    else {
        set towerang to towerang + 1.
        if OnOrbitalMount {
            sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
        else {
            sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
    }
}.

set tower6button3:onclick to {
    if towerang = 95 {}
    else {
        set towerang to 95.
        if OnOrbitalMount {
            sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
        else {
            sendMessage(Vessel(TargetOLM), ("MechazillaArms," + towerrot:tostring + ",1.0," + towerang:tostring + ",true")).
        }
    }
}.


set tower2button4:onclick to {
    if towerhgt = 0 {}
    else {
        set towerhgt to 0.
        if OnOrbitalMount {
            if RSS {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.8")).
            }
        }
        else {
            if RSS {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.8")).
            }
        }
    }
}.

set tower3button4:onclick to {
    if towerhgt = 0 {}
    else {
        set towerhgt to towerhgt - 1.
        if OnOrbitalMount {
            if RSS {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.8")).
            }
        }
        else {
            if RSS {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.8")).
            }
        }
    }
}.

set tower5button4:onclick to {
    if RSS {
        if towerhgt = 104 {}
        else {
            set towerhgt to towerhgt + 1.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
        }
    }
    else {
        if towerhgt = 65 {}
        else {
            set towerhgt to towerhgt + 1.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.5")).
            }
        }
    }
}.

set tower6button4:onclick to {
    if RSS {
        if towerhgt = 104 {}
        else {
            set towerhgt to 104.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (104 - towerhgt):tostring + ",0.8")).
            }
        }
    }
    else {
        if towerhgt = 65 {}
        else {
            set towerhgt to 65.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.8")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (65 - towerhgt):tostring + ",0.8")).
            }
        }
    }
}.


set tower8button2:onclick to {
    set towerpush to BoosterMinPusherDistance.
    if OnOrbitalMount {
        sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
    }
    else {
        sendMessage(Vessel(TargetOLM), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
    }
}.
set tower9button2:onclick to {
    set towerpush to ShipMinPusherDistance.
    if OnOrbitalMount {
        sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
    }
    else {
        sendMessage(Vessel(TargetOLM), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
    }
}.
set tower10button2:onclick to {
    if RSS {
        set towerpush to 20.
    }
    else {
        set towerpush to 12.5.
    }
    if OnOrbitalMount {
        sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",true")).
    }
    else {
        sendMessage(Vessel(TargetOLM), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",true")).
    }
}.
set tower11button2:onclick to {
    if RSS {
        if towerpushfwd < -9.5 {}
        else {
            set towerpushfwd to towerpushfwd - 0.25.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
        }
    }
    else {
        if towerpushfwd = -6 {}
        else {
            set towerpushfwd to towerpushfwd - 0.25.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
        }
    }
}.
set tower13button2:onclick to {
    if RSS {
        if towerpushfwd > 9.5 {}
        else {
            set towerpushfwd to towerpushfwd + 0.25.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
        }
    }
    else {
        if towerpushfwd = 6 {}
        else {
            set towerpushfwd to towerpushfwd + 0.25.
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
            else {
                sendMessage(Vessel(TargetOLM), ("MechazillaPushers," + towerpushfwd:tostring + ",0.2," + towerpush:tostring + ",false")).
            }
        }
    }
}.


set tower11button3:onclick to {
    if towerstab = 0 {}
    else {
        set towerstab to 0.
        if OnOrbitalMount {
            sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaStabilizers,0").
        }
        else {
            sendMessage(Vessel(TargetOLM), ("MechazillaStabilizers,0")).
        }
    }
}.

set tower13button3:onclick to {
    if towerstab = maxstabengage {}
    else {
        set towerstab to maxstabengage.
        if OnOrbitalMount {
            sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaStabilizers," + maxstabengage)).
        }
        else {
            sendMessage(Vessel(TargetOLM), ("MechazillaStabilizers," + maxstabengage)).
        }
    }
}.

set tower11button4:onclick to {
    Refuel().
}.

set tower13button4:onclick to {
    FindParts().
    if OnOrbitalMount {
        sendMessage(Processor(volume("OrbitalLaunchMount")), "EmergencyStop").
    }
    else {
        sendMessage(Vessel(TargetOLM), "EmergencyStop").
    }
}.


local maneuverstackhlayout to maneuverstack:addhlayout().
    set maneuverstackhlayout:style:bg to "starship_img/starship_main_square_bg".
local maneuverstackvlayout1 is maneuverstackhlayout:addvlayout().
    set maneuverstackvlayout1:style:vstretch to true.
local maneuverstackvlayout2 is maneuverstackhlayout:addvlayout().
local maneuverstackvlayout3 is maneuverstackhlayout:addvlayout().

local maneuver1label1 is maneuverstackvlayout1:addlabel("<b>Selected Maneuver:</b>").
    set maneuver1label1:style:wordwrap to false.
    set maneuver1label1:style:margin:top to 5.
    set maneuver1label1:style:margin:left to 10.
    set maneuver1label1:style:fontsize to 18.
    set maneuver1label1:style:width to 200.
    set maneuver1label1:style:height to 35.
    set maneuver1label1:style:align to "LEFT".
    set maneuver1label1:tooltip to "Select a Maneuver in the next window to start".
local ManeuverPicker is maneuverstackvlayout2:addpopupmenu().
    set ManeuverPicker:style:textcolor to white.
    set ManeuverPicker:style:fontsize to 18.
    set ManeuverPicker:style:margin:top to 5.
    set ManeuverPicker:style:width to 175.
    set ManeuverPicker:style:height to 35.
    set ManeuverPicker:style:border:v to 10.
    set ManeuverPicker:style:border:h to 10.
    set ManeuverPicker:style:bg to "starship_img/starship_background".
    set ManeuverPicker:style:normal:bg to "starship_img/starship_background".
    set ManeuverPicker:style:on:bg to "starship_img/starship_background_light".
    set ManeuverPicker:style:hover:bg to "starship_img/starship_background_light".
    set ManeuverPicker:style:hover_on:bg to "starship_img/starship_background_light".
    set ManeuverPicker:style:active:bg to "starship_img/starship_background_light".
    set ManeuverPicker:style:active_on:bg to "starship_img/starship_background_light".
    set ManeuverPicker:style:focused:bg to "starship_img/starship_background_light".
    set ManeuverPicker:style:focused_on:bg to "starship_img/starship_background_light".
    if ShipType = "Depot" {
        set ManeuverPicker:options to list("<color=grey><b>Select Maneuver</b></color>",
        "<b><color=grey>Auto-Dock</color></b>",
        "<b><color=white>Circularize at Pe</color></b>",
        "<b><color=white>Circularize at Ap</color></b>",
        "<b><color=white>Execute Burn</color></b>",
        "<b><color=white>Align Planes</color></b>").
    }
    else {
        set ManeuverPicker:options to list("<color=grey><b>Select Maneuver</b></color>",
        "<b><color=white>Auto-Dock</color></b>",
        "<b><color=white>Circularize at Pe</color></b>",
        "<b><color=white>Circularize at Ap</color></b>",
        "<b><color=white>Execute Burn</color></b>",
        "<b><color=white>Align Planes</color></b>").
    }
    set ManeuverPicker:tooltip to "Select a Maneuver here:  e.g.  docking, circularizing, performing a burn".
local maneuver3button is maneuverstackvlayout3:addbutton("<b>CREATE</b>").
    set maneuver3button:style:margin:top to 5.
    set maneuver3button:style:margin:left to 50.
    set maneuver3button:style:width to 100.
    set maneuver3button:style:height to 35.
    set maneuver3button:style:fontsize to 18.
    set maneuver3button:tooltip to "Create / Start / Execute Maneuver".
set maneuver3button:enabled to false.

local maneuver2label1 is maneuverstackvlayout1:addlabel("").
    set maneuver2label1:style:wordwrap to false.
    set maneuver2label1:style:fontsize to 18.
    set maneuver2label1:style:margin:left to 10.
    set maneuver2label1:style:width to 200.
    set maneuver2label1:style:height to 30.
    set maneuver2label1:style:align to "LEFT".
    set maneuver2label1:tooltip to "Select a Target for Auto-Docking (needs to be within 10km distance)".
local maneuver2label2 is maneuverstackvlayout2:addlabel("").
    set maneuver2label2:style:wordwrap to false.
    set maneuver2label2:style:fontsize to 18.
    set maneuver2label2:style:width to 200.
    set maneuver2label2:style:height to 30.
    set maneuver2label2:style:align to "LEFT".
    set maneuver2label2:tooltip to "".
local TargetPicker is maneuverstackvlayout2:addpopupmenu().
    set TargetPicker:style:textcolor to white.
    set TargetPicker:style:fontsize to 12.
    set TargetPicker:style:width to 175.
    set TargetPicker:style:height to 30.
    set TargetPicker:style:border:v to 10.
    set TargetPicker:style:border:h to 10.
    set TargetPicker:style:bg to "starship_img/starship_background".
    set TargetPicker:style:normal:bg to "starship_img/starship_background".
    set TargetPicker:style:on:bg to "starship_img/starship_background_light".
    set TargetPicker:style:hover:bg to "starship_img/starship_background_light".
    set TargetPicker:style:hover_on:bg to "starship_img/starship_background_light".
    set TargetPicker:style:active:bg to "starship_img/starship_background_light".
    set TargetPicker:style:active_on:bg to "starship_img/starship_background_light".
    set TargetPicker:style:focused:bg to "starship_img/starship_background_light".
    set TargetPicker:style:focused_on:bg to "starship_img/starship_background_light".
    set TargetPicker:options to list("<color=grey><b>Select Target</b></color>").
    set TargetPicker:tooltip to "Select a Target here (targets are checked every 5 seconds)".
TargetPicker:hide().
local maneuver2textfield2 is maneuverstackvlayout2:addtextfield("75").
    set maneuver2textfield2:style:width to 175.
    set maneuver2textfield2:style:height to 30.
    set maneuver2textfield2:tooltip to "".
maneuver2textfield2:hide().
local maneuver2label3 is maneuverstackvlayout3:addlabel("").
    set maneuver2label3:style:wordwrap to false.
    set maneuver2label3:style:fontsize to 18.
    set maneuver2label3:style:width to 175.
    set maneuver2label3:style:height to 30.
    set maneuver2label3:style:align to "LEFT".
    set maneuver2label3:tooltip to "".

local maneuver3label1 is maneuverstackvlayout1:addlabel("").
    set maneuver3label1:style:wordwrap to false.
    set maneuver3label1:style:fontsize to 18.
    set maneuver3label1:style:margin:left to 10.
    set maneuver3label1:style:width to 200.
    set maneuver3label1:style:height to 30.
    set maneuver3label1:style:align to "LEFT".
    set maneuver3label1:tooltip to "".
local maneuver3label2 is maneuverstackvlayout2:addlabel("").
    set maneuver3label2:style:wordwrap to false.
    set maneuver3label2:style:fontsize to 18.
    set maneuver3label2:style:width to 200.
    set maneuver3label2:style:height to 30.
    set maneuver3label2:style:align to "LEFT".
    set maneuver3label2:tooltip to "".
local maneuver3label3 is maneuverstackvlayout3:addlabel("").
    set maneuver3label3:style:wordwrap to false.
    set maneuver3label3:style:fontsize to 18.
    set maneuver3label3:style:width to 175.
    set maneuver3label3:style:height to 30.
    set maneuver3label3:style:align to "LEFT".
    set maneuver3label3:tooltip to "".


set ManeuverPicker:onchange to {
    parameter choice.
    if choice = "<color=grey><b>Select Maneuver</b></color>" {
        set maneuver2label1:text to "".
        set maneuver3label1:text to "".
        set maneuver3label2:text to "".
        set maneuver3label3:text to "".
        set maneuver3button:text to "<b>CREATE</b>".
        set maneuver3button:enabled to false.
        maneuver2textfield2:hide().
        TargetPicker:hide().
        maneuver2label2:show().
    }
    if choice = "<b><color=white>Auto-Dock</color></b>" {
        set maneuver3label1:text to "".
        set maneuver3label2:text to "".
        set maneuver3label3:text to "".
        set maneuver2label1:text to "<b>Select Target (<10km):</b>".
        set maneuver3button:text to "<b>START</b>".
        set maneuver3button:enabled to true.
        maneuver2label2:hide().
        maneuver2textfield2:hide().
        TargetPicker:show().
    }
    if choice = "<b><color=grey>Auto-Dock</color></b>" {
        set maneuver3label1:text to "<b><color=grey>Auto-docking is disabled for Depot (due to low RCS capability)..</color></b>".
        set maneuver3label2:text to "".
        set maneuver3label3:text to "".
        //set maneuver2label1:text to "<b>Select Target (<10km):</b>".
        //set maneuver3button:text to "<b>START</b>".
        //set maneuver3button:enabled to true.
        //maneuver2label2:hide().
        //maneuver2textfield2:hide().
        //TargetPicker:show().
    }
    if choice = "<b><color=white>Circularize at Pe</color></b>" {
        set maneuver2label1:text to "".
        set maneuver3label1:text to "".
        set maneuver3label2:text to "".
        set maneuver3label3:text to "".
        set maneuver3button:text to "<b>CREATE</b>".
        set maneuver3button:enabled to true.
        maneuver2textfield2:hide().
        TargetPicker:hide().
        maneuver2label2:show().
    }
    if choice = "<b><color=white>Circularize at Ap</color></b>" {
        set maneuver2label1:text to "".
        set maneuver3label1:text to "".
        set maneuver3label2:text to "".
        set maneuver3label3:text to "".
        set maneuver3button:text to "<b>CREATE</b>".
        set maneuver3button:enabled to true.
        maneuver2textfield2:hide().
        TargetPicker:hide().
        maneuver2label2:show().
    }
    if choice = "<b><color=white>Execute Burn</color></b>" {
        if hasnode {
            if nextnode:deltav:mag > rcsRaptorBoundary {
                set maneuver2label1:text to "<b>Burn @:  </b><color=yellow>" + timestamp(nextnode:time):full + "</color>           <b>Thrust:  </b><color=magenta>VAC Engines</color>".
                if not SHipType:contains("SN") if VACEngines[0]:hassuffix("activate") set MaxAccel to (VACEngines[0]:possiblethrust * NrOfVacEngines) / ship:mass.
            }
            else {
                set maneuver2label1:text to "<b>Burn @:  </b><color=yellow>" + timestamp(nextnode:time):full + "</color>           <b>Thrust:  </b><color=magenta>RCS Thrusters</color>".
                if RSS {
                    set MaxAccel to 100/ship:mass.
                }
                else {
                    set MaxAccel to 40/ship:mass.
                }
            }
            set BurnAccel to min(29.62, MaxAccel).
            set BurnDuration to nextnode:deltav:mag / BurnAccel.
            set maneuver3label1:text to "<b>ΔV:  </b><color=yellow>" + round(nextnode:deltav:mag, 1) + "m/s</color>           Burn Duration:  <color=yellow>" + timeSpanCalculator(BurnDuration) + "</color>".
            set maneuver3label2:text to "".
            set maneuver3label3:text to "".
        }
        else {
            set maneuver2label1:text to "".
            set maneuver3label1:text to "".
            set maneuver3label2:text to "".
            set maneuver3label3:text to "".
        }
        set maneuver3button:text to "<b>EXECUTE</b>".
        set maneuver3button:enabled to true.
        maneuver2textfield2:hide().
        TargetPicker:hide().
        maneuver2label2:show().
    }
    if choice = "<b><color=white>Align Planes</color></b>" {
        set maneuver2label1:text to "".
        set maneuver3label1:text to "".
        set maneuver3label2:text to "".
        set maneuver3label3:text to "".
        set maneuver3button:text to "<b>CREATE</b>".
        set maneuver3button:enabled to true.
        maneuver2textfield2:hide().
        TargetPicker:hide().
        maneuver2label2:show().
    }
}.


set TargetPicker:onchange to {
    parameter choice.
    if choice = "<color=grey><b>Select Target</b></color>" {
        set maneuver3label1:text to "".
        set maneuver3label2:text to "".
        set maneuver3label3:text to "".
        set TargetSelected to false.
    }
    else {
        if KUniverse:activevessel = vessel(ship:name) {}
        else {
            ShipsInOrbit().
            set KUniverse:activevessel to vessel(ship:name).
        }
        set target to Vessel(choice).
        set TargetSelected to true.
    }
}.

set maneuver3button:onclick to {
    if not AutodockingIsRunning {
        Droppriority().
        if ManeuverPicker:text = "<color=grey><b>Select Maneuver</b></color>" {

        }
        if ManeuverPicker:text = "<b><color=white>Auto-Dock</color></b>" {
            if TargetPicker:text = "" or TargetPicker:text = "<color=grey><b>Select Target</b></color>" {}
            else {
                AutoDocking().
            }
        }
        if ManeuverPicker:text = "<b><color=white>Circularize at Pe</color></b>" {
            set PerformingManeuver to true.
            set launchlabel:style:textcolor to grey.
            set landlabel:style:textcolor to grey.
            if eta:periapsis > 0 {
                if hasnode {
                    remove nextnode.
                    wait 0.001.
                }
                set OrbitalVelocity to ship:body:radius * sqrt(Planet1G / (ship:body:radius + periapsis)).
                set ProgradeVelocity to OrbitalVelocity - velocityat(ship, time:seconds + eta:periapsis):orbit:mag.
                if not (KUniverse:activevessel = vessel(ship:name)) {
                    set KUniverse:activevessel to vessel(ship:name).
                }
                PerformBurn(eta:periapsis, ProgradeVelocity, 0, 0, "Circ").
            }
            else {
                ShowHomePage().
                set message1:text to "<b><color=yellow>Can't circularize when escaping..</color></b>".
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                wait 3.
                set message1:text to "".
            }
            set PerformingManeuver to false.
        }
        if ManeuverPicker:text = "<b><color=white>Circularize at Ap</color></b>" {
            set PerformingManeuver to true.
            set launchlabel:style:textcolor to grey.
            set landlabel:style:textcolor to grey.
            if apoapsis > 0 {
                if hasnode {
                    remove nextnode.
                    wait 0.001.
                }
                set OrbitalVelocity to ship:body:radius * sqrt(Planet1G / (ship:body:radius + apoapsis)).
                set ProgradeVelocity to OrbitalVelocity - velocityat(ship, time:seconds + eta:apoapsis):orbit:mag.
                if not (KUniverse:activevessel = vessel(ship:name)) {
                    set KUniverse:activevessel to vessel(ship:name).
                }
                PerformBurn(eta:apoapsis, ProgradeVelocity, 0, 0, "Circ").
            }
            else {
                ShowHomePage().
                set message1:text to "<b><color=yellow>Can't circularize when escaping..</color></b>".
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                wait 3.
                set message1:text to "".
            }
            set PerformingManeuver to false.
        }
        if ManeuverPicker:text = "<b><color=white>Execute Burn</color></b>" {
            set PerformingManeuver to true.
            set launchlabel:style:textcolor to grey.
            set landlabel:style:textcolor to grey.
            if hasnode {
                if not (KUniverse:activevessel = vessel(ship:name)) {
                    set KUniverse:activevessel to vessel(ship:name).
                }
                PerformBurn(nextnode:eta, nextnode:prograde, nextnode:normal, nextnode:radialout, "Execute").
            }
            else {
                ShowHomePage().
                set message1:text to "<b><color=yellow>No Maneuver Node found..</color></b>".
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                wait 3.
                set message1:text to "".
            }
            set PerformingManeuver to false.
        }
        if ManeuverPicker:text = "<b><color=white>Align Planes</color></b>" {
            set PerformingManeuver to true.
            set launchlabel:style:textcolor to grey.
            set landlabel:style:textcolor to grey.

            if hasnode {
                remove nextnode.
                wait 0.001.
            }

            if not (hastarget) {
                ShowHomePage().
                set message1:text to "<b><color=yellow>Select a Target first..</color></b>".
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                wait 3.
                set message1:text to "".
                return.
            }

            set AscNode to relative_asc_node(ship:orbit, target:orbit).
            //set AscNodeDraw to vecdraw(AscNode, AscNode, green, "AN", 20, true, 0.005, true, true).

            set DegreesToAN to vang(AscNode, body:position - ship:position).
            if vdot(velocity:orbit, AscNode) > 0 {
                set DegreesToAN to 360 - DegreesToAN.
            }
            set TimeToAN to DegreesToAN / 360 * ship:orbit:period.
            if TimeToAN < 0.5 * ship:orbit:period {
                set TimeToDN to TimeToAN + 0.5 * ship:orbit:period.
            }
            else {
                set TimeToDN to TimeToAN - 0.5 * ship:orbit:period.
            }

            //print "Degrees to AN: " + DegreesToAN.
            //print "Time to AN: " + TimeToAN.
            //print "Time to DN: " + TimeToDN.

            if TimeToDN < TimeToAN {
                set TimeToNode to TimeToDN.
                set WhichNode to -1.
            }
            else {
                set TimeToNode to TimeToAN.
                set WhichNode to 1.
            }

            set NormalVelocity to 0.
            set RelInc to 90.
            set LastRelInc to RelInc.
            until RelInc > LastRelInc {
                set LastRelInc to RelInc.
                //print "last: " + LastRelInc.
                set burn to node(time:seconds + TimeToNode, 0, NormalVelocity, 0).
                add burn.
                set RelInc to relative_inc(orbitat(ship, time:seconds + TimeToNode + 30), target:orbit).
                //print "Relative Inclination: " + RelInc.
                set NormalVelocity to NormalVelocity - WhichNode * 5 * RelInc.
                remove burn.
            }
            //print "Normal Velocity: " + NormalVelocity.

            if not (KUniverse:activevessel = vessel(ship:name)) {
                set KUniverse:activevessel to vessel(ship:name).
            }
            PerformBurn(timestamp(time:seconds + TimeToNode), 0, NormalVelocity, 0, "Align").

            set PerformingManeuver to false.
        }
    }
}.



local statusbar is box_all:addhlayout().
    set statusbar:style:margin:h to 0.
    set statusbar:style:height to 35.
local tooltip is statusbar:addtipdisplay().
    set tooltip:style:wordwrap to false.
    set tooltip:style:hstretch to false.
    set tooltip:style:vstretch to true.
    set tooltip:style:fontsize to 13.
    set tooltip:style:textcolor to rgb(0.75, 0.75, 0.75).
    set tooltip:style:margin:left to 10.
    set tooltip:style:width to 1.
local status1 is statusbar:addlabel().
    set status1:style:wordwrap to false.
    set status1:style:vstretch to true.
    set status1:style:margin:left to 10.
    set status1:style:fontsize to 16.
local statusstretch1 is statusbar:addlabel().
    set statusstretch1:style:hstretch to true.
local status2 is statusbar:addlabel().
    set status2:style:wordwrap to false.
    set status2:style:vstretch to true.
    set status2:style:fontsize to 16.
    set status2:style:align to "CENTER".
local statusstretch2 is statusbar:addlabel().
    set statusstretch2:style:hstretch to true.
local status3 is statusbar:addlabel().
    set status3:style:vstretch to true.
    set status3:style:wordwrap to false.
    set status3:style:width to 80.
    set status3:style:border:top to 0.
    set status3:style:border:bottom to 0.
    set status3:style:border:left to 0.
    set status3:style:border:right to 0.
    set status3:style:overflow:top to -3.
    set status3:style:overflow:bottom to -3.
    set status3:style:overflow:left to -60.
    set status3:style:overflow:right to 0.
    set status3:style:fontsize to 16.
    set status3:style:align to "RIGHT".
local execute is statusbar:addbutton("<b>EXECUTE</b>").
    set execute:style:width to 75.
    set execute:style:margin:left to 10.
    set execute:tooltip to "Execute selected Command".

local cancel is statusbar:addbutton("<b>CANCEL</b>").
    set cancel:style:width to 65.
    set cancel:tooltip to "Cancel selected Command".

set execute:onclick to {
    LogToFile("Execute button clicked").
    if not InhibitExecute {
        if LandButtonIsRunning or LaunchButtonIsRunning or PerformingManeuver or AutodockingIsRunning or ClosingIsRunning {
            LogToFile("Executing").
            set executeconfirmed to 1.
            set execute:pressed to false.
        }
    }
}.

set cancel:onclick to {
    LogToFile("Cancel button clicked").
    if not InhibitCancel {
        if LandButtonIsRunning or LaunchButtonIsRunning or AutodockingIsRunning or PerformingManeuver or ClosingIsRunning {
            LogToFile("Cancelling").
            set cancelconfirmed to 1.
            set cancel:pressed to false.
        }
        if ShipIsDocked {
            LogToFile("Undocking").
            Tank:getmodule("ModuleDockingNode"):doevent("undock").
            set TimeSinceDock to 0.
        }
    }
}.

    
set launchbutton:ontoggle to {
    parameter click.
    if not LaunchButtonIsRunning and not LaunchComplete {
        set LaunchButtonIsRunning to true.
        set config:ipu to 1800.
        set PreLaunchStuffDone to false.
        when PreLaunchStuffDone then set config:ipu to CPUSPEED.
        LogToFile("Launch button clicked").
        ShowButtons(0).
        Droppriority().
        set landlabel:style:textcolor to grey.
        set landlabel:style:bg to "starship_img/starship_background".
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        set tgtspeed to ship:body:radius * sqrt(Planet1G / (ship:body:radius + TargetAp)).
        if click {
            if ship:body:atm:exists and Boosterconnected {
                if not (CheckFullTanks()) {
                    ShowHomePage().
                    InhibitButtons(0, 0, 0).
                    set message1:text to "<b><color=red>Error: Not all tanks are full!</color></b> <color=yellow>(launch may fail)</color>".
                    set message2:text to "<b>Refuel before proceeding? </b>".
                    set message3:text to "<b>Start refuelling <color=white>or</color> cancel refuelling?</b>".
                    //set message3:text to missingStuffWhere.
                    //set message3:text to missingStuffWhat.
                    set message3:style:textcolor to cyan.
                    set execute:text to "<b>REFUEL</b>".
                    if confirm() {
                        set DeltaVCheck to false.
                        set message3:style:textcolor to white.
                        set message3:text to "".
                        set execute:text to "<b>EXECUTE</b>".
                        InhibitButtons(0, 1, 1).
                        Refuel().
                    }
                    else {
                        set message3:style:textcolor to white.
                        set execute:text to "<b>EXECUTE</b>".
                    }
                }
                set runningprogram to "Input".
                set targetap to OriginalTargetAp.
                updateCargoPage().
                if alt:radar < 120 {
                    if vang(ship:facing:topvector, heading(90,0):vector) < 30 or ShipType = "Crew" {
                        set Launch180 to true.
                    }
                    else {
                        set Launch180 to false.
                    }
                    ShipsInOrbit().
                    if BoosterAlreadyExists {
                        LogToFile("Launch cancelled due to other Booster found").
                        set message1:text to "<b>Error: Recover other Boosters first!</b>".
                        set message2:text to "".
                        set message3:text to "".
                        set message1:style:textcolor to yellow.
                        set textbox:style:bg to "starship_img/starship_main_square_bg".
                        wait 3.
                        ClearInterfaceAndSteering().
                        set PreLaunchStuffDone to true.
                        return.
                    }
                    if not (BoosterCorrectVariant) {
                        LogToFile("Launch cancelled due to wrong Booster Type").
                        set message1:text to "<b>Error: Wrong Booster Variant!</b>".
                        set message2:text to "<b>Select Booster 9 Variant..</b>".
                        set message3:text to "".
                        set message1:style:textcolor to yellow.
                        set textbox:style:bg to "starship_img/starship_main_square_bg".
                        wait 3.
                        ClearInterfaceAndSteering().
                        set PreLaunchStuffDone to true.
                        return.
                    }
                    if TowerAlreadyExists {
                        LogToFile("Launch cancelled due to other Tower found").
                        set message1:text to "<b>Error: Recover other Towers first!</b>".
                        set message2:text to "".
                        set message3:text to "".
                        set message1:style:textcolor to yellow.
                        set textbox:style:bg to "starship_img/starship_main_square_bg".
                        wait 3.
                        ClearInterfaceAndSteering().
                        return.
                    }
                    
                    if CargoMass < MaxCargoToOrbit + 1 and cargo1text:text = "Closed" {
                        ShowHomePage().
                        InhibitButtons(0, 0, 0).
                        set LaunchToTargetOrbit to false.
                        set LaunchIntoLAN to false.
                        set SavedInclination to setting3:text.
                        if ShipsInOrbit():length > 0 {
                            set TargetShip to false.
                            until false {
                                for tship in ShipsInOrbit {
                                    if RSS {
                                        set message1:text to "<b>Launch to Intercept Orbit</b>  (± " + ((targetap - 10000) / 1000) + "km, " + round(tship:orbit:inclination, 2) + "°)".
                                    }
                                    else if KSRSS {
                                        set message1:text to "<b>Launch to Intercept Orbit</b>  (± " + ((targetap - 5000) / 1000) + "km, " + round(tship:orbit:inclination, 2) + "°)".
                                    }
                                    else {
                                        set message1:text to "<b>Launch to Intercept Orbit</b>  (± " + ((targetap - 2500) / 1000) + "km, " + round(tship:orbit:inclination, 2) + "°)".
                                    }
                                    set message2:text to "<b>Rendezvous Target:  <size=17><color=green>" + tship:name + "</color></size></b>".
                                    set message3:text to "<b>Confirm <color=white>or</color> Cancel?</b>".
                                    set message3:style:textcolor to cyan.
                                    set execute:text to "<b>CONFIRM</b>".
                                    if confirm() {
                                        set TargetShip to tship.
                                        set setting3:text to round(tship:orbit:inclination, 2) + "°".
                                        break.
                                    }
                                }
                                break.
                            }
                            set execute:text to "<b>LAUNCH</b>".
                        }
                        if hastarget and TargetShip = 0 {
                            set message1:text to "<b>Launch to coplanar orbit</b>  (± " + (targetap / 1000) + "km, " + round(target:orbit:inclination, 2) + "°)".
                            if ship:geoposition:lat > min(target:orbit:inclination, 180 - target:orbit:inclination) {
                                set message2:text to "<b>Target: </b>" + target:name + "   <color=yellow><b>ΔPlane: </b>" + round(ship:geoposition:lat - min(target:orbit:inclination, 180 - target:orbit:inclination), 2) + "°</color>".
                            }
                            else {
                                set message2:text to "<b>Target: </b>" + target:name.
                            }
                            set message3:text to "<b>Confirm <color=white>or</color> Cancel?</b>".
                            set message3:style:textcolor to cyan.
                            set execute:text to "<b>CONFIRM</b>".
                            if confirm() {
                                set LaunchToTargetOrbit to true.
                            }
                        }
                        set IntendedInc to setting3:text:split("°")[0]:toscalar(0).
                        if RSS and IntendedInc = 0.1 set IntendedInc to 29.
                        set setting3:text to IntendedInc+"°".
                        set data to LAZcalc_init(targetap, IntendedInc).
                        if data[0] = abs(IntendedInc) {}
                        else {
                            set message1:text to "<b><color=yellow>Inclination impossible from current latitude..</color></b>".
                            set message2:text to "<b>Setting Inclination to:  </b>" + round(data[0], 1) + "°".
                            set message3:text to "<b>Confirm <color=white>or</color> Cancel?</b>".
                            set message3:style:textcolor to cyan.
                            set execute:text to "<b>CONFIRM</b>".
                            if confirm() {}
                            else {
                                set setting3:text to IntendedInc + "°".
                                set execute:text to "<b>EXECUTE</b>".
                                LogToFile("Launch Function cancelled").
                                ClearInterfaceAndSteering().
                                set setting3:text to SavedInclination.
                                set PreLaunchStuffDone to true.
                                return.
                            }
                        }

                        if oldBooster or HSRJetQuest {   
                            set message1:text to "<b>HSR Jettison after Boostback?</b>".
                            set message2:text to "".
                            set message3:text to "<b><color=green>Confirm</color> <color=white>or</color> <color=red>Deny</color> ?</b>".
                            set execute:text to "<b>CONFIRM</b>".
                            set cancel:text to "<b>DENY</b>".
                            if confirm() {
                                set DeltaVCheck to true.
                                set HSRJet to true.
                            } else {
                                set HSRJet to false.
                                set DeltaVCheck to true.
                            }
                            set message1:text to "".
                            set message2:text to "".
                            set message3:text to "".
                        } else {
                            set HSRJet to true.
                            set DeltaVCheck to true.
                            set message1:text to "".
                            set message2:text to "".
                            set message3:text to "".
                        }
                        if not (TargetShip = 0) {
                            if RSS {
                                set targetap to targetap - 10000.
                            }
                            else if KSRSS {
                                set targetap to targetap - 5000.
                            }
                            else {
                                set targetap to targetap - 2500.
                            }
                            set message1:text to "<b>Launch to Intercept Orbit</b>  (± " + (targetap / 1000) + "km, " + round(TargetShip:orbit:inclination, 2) + "°)".
                            set message2:text to "<b>Target Ship:  <color=green>" + TargetShip:name + "</color></b>".
                        }
                        else if hastarget and LaunchToTargetOrbit {
                            if ship:geoposition:lat > min(target:orbit:inclination, 180 - target:orbit:inclination) {
                                set message1:text to "<b>Launch to Parking Orbit</b>  (± " + (targetap / 1000) + "km, " + round(ship:geoposition:lat, 2) + "°)".
                            }
                            else {
                                set message1:text to "<b>Launch to Parking Orbit</b>  (± " + (targetap / 1000) + "km, " + round(target:orbit:inclination, 2) + "°)".
                            }
                            //set message2:text to "<b>Booster Return to Launch Site</b>".
                        }
                        else {
                            set message1:text to "<b>Launch to Parking Orbit</b>  (± " + (targetap / 1000) + "km, " + round(setting3:text:split("°")[0]:toscalar(0), 2) + "°)".
                            //set message2:text to "<b>Booster Return to Launch Site</b>".
                        }

                        set message3:text to "<b>Launch <color=white>or</color> Cancel?</b>".
                        set message1:style:textcolor to white.
                        set message2:style:textcolor to white.
                        set message3:style:textcolor to cyan.
                        set execute:text to "<b>LAUNCH</b>".
                        set launchlabel:style:textcolor to white.
                        if confirm() {
                            set execute:text to "<b>EXECUTE</b>".
                            LogToFile("Starting Launch Function").
                            print "1".
                            sendMessage(processor(volume("Booster")),"Countdown").
                            sendMessage(processor(volume("OrbitalLaunchMount")),"Countdown").
                            print "2".
                            set MissionTimer to time:seconds-TMinusCountdown.
                            SaveToSettings("Launch Time", time:seconds+TMinusCountdown).
                            print "3".
                            if TargetShip = 0 and not hastarget {}
                            else if not (TargetShip = 0) {
                                if RSS {
                                    set LaunchTimeSpanInSeconds to 510.
                                    if ShipType:contains("Block3") set LaunchTimeSpanInSeconds to 460.
                                    set LaunchDistance to 1450000.
                                }
                                else if KSRSS {
                                    set LaunchTimeSpanInSeconds to 300.
                                    if ShipType:contains("Block3") set LaunchTimeSpanInSeconds to 270.
                                    set LaunchDistance to 700000.
                                }
                                else {
                                    set LaunchTimeSpanInSeconds to 275.
                                    if ShipType:contains("Block3") set LaunchTimeSpanInSeconds to 250.
                                    set LaunchDistance to 200000.
                                }
                                set target to TargetShip.
                                if abs(TargetShip:orbit:inclination) < 0.5 and stock {
                                    set LongitudeToRendezvous to 360 * (LaunchTimeSpanInSeconds / TargetShip:orbit:period) - 5.
                                    set OrbitalCircumferenceDelta to (((LongitudeToRendezvous / 360) * 471239) / 4241150) * 360 * 0.5.
                                    set LongitudeToRendezvous to LongitudeToRendezvous - OrbitalCircumferenceDelta.

                                    //print "delta Longitude: " + LongitudeToRendezvous.

                                    set IdealLaunchTargetShipsLongitude to ship:geoposition:lng + (LaunchDistance / (1000 * Planet1Degree)) - LongitudeToRendezvous.

                                    //print "Launch when Target passes Longitude: " + IdealLaunchTargetShipsLongitude.

                                    set LaunchToRendezvousLng to mod(IdealLaunchTargetShipsLongitude - TargetShip:geoposition:lng, 360).
                                    if LaunchToRendezvousLng < 0 {
                                        set LaunchToRendezvousLng to 360 + LaunchToRendezvousLng.
                                    }
                                    set LaunchToRendezvousTime to (LaunchToRendezvousLng / 360) * TargetShip:orbit:period.
                                    set LaunchToRendezvousTime to LaunchToRendezvousTime + (LaunchToRendezvousTime + LaunchTimeSpanInSeconds) / body:rotationperiod * TargetShip:orbit:period.

                                    set LaunchTime to time:seconds + LaunchToRendezvousTime - TMinusCountdown - 2.
                                }
                                else {
                                    launchWindow(TargetShip, 0).
                                    if launchWindowList[0] = -1 or launchWindowList[0] = -2 {
                                        ShowHomePage().
                                        if launchWindowList[0] = -1 {
                                            set message1:text to "<b>No close encounters found (31 days)..</b>".
                                            set message2:text to "<b>Try again later..</b>".
                                        }
                                        else {
                                            set message1:text to "<b>Error: Not crossing target plane..</b>".
                                            set message2:text to "".
                                        }
                                        set message3:text to "".
                                        set message1:style:textcolor to yellow.
                                        set message2:style:textcolor to yellow.
                                        set message3:style:textcolor to yellow.
                                        set textbox:style:bg to "starship_img/starship_main_square_bg".
                                        InhibitButtons(0, 1, 1).
                                        wait 3.
                                        ClearInterfaceAndSteering().
                                        set setting3:text to SavedInclination.
                                        set PreLaunchStuffDone to true.
                                        return.
                                    }
                                    set LaunchTime to time:seconds + launchWindowList[0] - TMinusCountdown - 2.
                                    set targetincl to launchWindowList[1].
                                    set setting3:text to (round(targetincl, 2) + "°").
                                    print "Launch Time: " + LaunchTime.
                                }
                                InhibitButtons(1, 1, 0).
                                set cancel:text to "<b>ABORT</b>".
                                set cancel:style:textcolor to red.
                                set message3:style:textcolor to white.
                                set runningprogram to "Countdown".
                                until time:seconds > LaunchTime or cancelconfirmed {
                                    TimeWarp(LaunchTime, 0).
                                    set message1:text to "<b>All Systems:              <color=green>GO</color></b>".
                                    set message2:text to "<b>Launch to:                 <size=17><color=green>" + TargetShip:name + "</color></size></b>".
                                    set message3:text to "<b>Time to Ignition:</b>    " + timeSpanCalculator(LaunchTime - time:seconds + TMinusCountdown - 1).
                                    BackGroundUpdate().
                                }
                                if cancelconfirmed or time:seconds > LaunchTime + 5 {
                                    ClearInterfaceAndSteering().
                                    set setting3:text to SavedInclination.
                                    set PreLaunchStuffDone to true.
                                    return.
                                }
                            }
                            print "4".
                            if hastarget and TargetShip = 0 and LaunchToTargetOrbit {
                                launchWindow(target, 0).
                                if launchWindowList[0] = -1 or launchWindowList[0] = -2 {
                                    ShowHomePage().
                                    if launchWindowList[0] = -1 {
                                        set message1:text to "<b>No close encounters found (31 days)..</b>".
                                        set message2:text to "<b>Try again later..</b>".
                                    }
                                    else {
                                        set message1:text to "<b>Error: Not crossing target plane..</b>".
                                        set message2:text to "<b>Unsetting target..</b>".
                                        set target to "".
                                    }
                                    set message3:text to "".
                                    set message1:style:textcolor to yellow.
                                    set message2:style:textcolor to yellow.
                                    set message3:style:textcolor to yellow.
                                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                                    InhibitButtons(0, 1, 1).
                                    wait 3.
                                    ClearInterfaceAndSteering().
                                    set setting3:text to SavedInclination.
                                    set PreLaunchStuffDone to true.
                                    return.
                                }
                                set LaunchTime to time:seconds + launchWindowList[0] - TMinusCountdown - 2.
                                set targetincl to launchWindowList[1].
                                set setting3:text to (round(targetincl, 2) + "°").
                                print "Launch Time: " + LaunchTime.
                                InhibitButtons(1, 1, 0).
                                set cancel:text to "<b>ABORT</b>".
                                set cancel:style:textcolor to red.
                                set message3:style:textcolor to white.
                                set runningprogram to "Countdown".
                                until time:seconds > LaunchTime or cancelconfirmed {
                                    TimeWarp(LaunchTime, 0).
                                    set message1:text to "<b>All Systems:              <color=green>GO</color></b>".
                                    set message2:text to "<b>Launch to:                 <color=green>" + target:name + "</color></b>".
                                    set message3:text to "<b>Time to Ignition:</b>    " + timeSpanCalculator(LaunchTime - time:seconds + TMinusCountdown - 1).
                                    BackGroundUpdate().
                                }
                                if cancelconfirmed or time:seconds > LaunchTime + 5 {
                                    ClearInterfaceAndSteering().
                                    set setting3:text to SavedInclination.
                                    set PreLaunchStuffDone to true.
                                    return.
                                }
                            }
                            if cancelconfirmed {
                                ClearInterfaceAndSteering().
                                set setting3:text to SavedInclination.
                                set PreLaunchStuffDone to true.
                                return.
                            }
                            print "5".
                            Launch().
                        }
                        else {
                            set execute:text to "<b>EXECUTE</b>".
                            LogToFile("Launch Function cancelled").
                            set setting3:text to SavedInclination.
                            ClearInterfaceAndSteering().
                        }
                    }
                    else {
                        print "cargo fail".
                        ShowHomePage().
                        if CargoMass > MaxCargoToOrbit + 1 {
                            LogToFile("Launch cancelled due to too much Cargo").
                            set message1:text to "<b>Error: Over Max Payload.. </b>(" + round(CargoMass) + " kg)".
                            set message2:text to "<b>Maximum Payload: </b>" + MaxCargoToOrbit + " kg".
                            set message3:text to "<b></b>".
                            print "1".
                        }
                        else if cargo1text:text = "Open" or cargo1text:text = "Moving..." {
                            LogToFile("Launch cancelled due to Cargo Door Open").
                            set message1:text to "<b>Error: Cargo Door still open!</b>".
                            set message2:text to "<b>Please close the Cargo Door and try again.</b>".
                            set message3:text to "<b></b>".
                            print "2".
                        }
                        set message3:text to "<b>Launch cancelled.</b>".
                        set message1:style:textcolor to yellow.
                        set message2:style:textcolor to yellow.
                        set message3:style:textcolor to yellow.
                        set textbox:style:bg to "starship_img/starship_main_square_bg".
                        wait 3.
                        ClearInterfaceAndSteering().
                    }
                }
                else if verticalspeed > 1 and periapsis < 70000 {
                    LogToFile("Starting Launch Function").
                    Launch().
                }
                else {
                    ShowHomePage().
                    LogToFile("Launch cancelled due to conditions not fulfilled").
                    set message1:text to "<b>Error: Conditions not fulfilled..</b>".
                    set message2:text to "<b>Launch cancelled.</b>".
                    set message3:text to "".
                    set message1:style:textcolor to yellow.
                    set message2:style:textcolor to yellow.
                    set message3:style:textcolor to yellow.
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    wait 3.
                    ClearInterfaceAndSteering().
                }
            }
            else if airspeed > 10 and periapsis < 0 and verticalspeed > 0 {
                Launch().
            }
            else {
                ShowHomePage().
                LogToFile("Launch cancelled due to conditions not fulfilled").
                if Boosterconnected {
                    set message1:text to "<b>Error: You're not on the right planet..</b>".
                }
                else {
                    set message1:text to "<b>Error: No Booster found..</b>".
                }
                set message2:text to "<b>Launch cancelled.</b>".
                set message3:text to "".
                set message1:style:textcolor to yellow.
                set message2:style:textcolor to yellow.
                set message3:style:textcolor to yellow.
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                wait 3.
                ClearInterfaceAndSteering().
            }
        }
        else {
            LogToFile("Launch button UNclicked").
            ClearInterfaceAndSteering().
        }
    }
}.


set landbutton:ontoggle to {
    parameter click.
    if not LandButtonIsRunning {
        set config:ipu to 2000.
        if ShipIsDocked {
            ShowHomePage().
            set textbox:style:bg to "starship_img/starship_main_square_bg".
            set message1:text to "<b><color=yellow>Ship is still docked!</color></b>".
            set message2:text to "".
            set message3:text to "".
            wait 3.
            ClearInterfaceAndSteering().
            return.
        }
        set LandButtonIsRunning to true.
        LogToFile("Land button clicked").
        ShowButtons(0).
        ShipsInOrbit().
        Droppriority().
        for eng in SLEngines {
            if eng:hassuffix("activate") if eng:getmodule("ModuleSEPRaptor"):hasaction("disable actuate out") eng:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
        }
        set message1:style:textcolor to white.
        set message2:style:textcolor to white.
        set message3:style:textcolor to white.
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        if click and not (ShipType = "Expendable") and not (ShipType = "Depot") {
            if ship:body:atm:exists {
                ShowHomePage().
                FindParts().
                SetPlanetData().
                if CargoMass > MaxReEntryCargoThickAtmo and CargoCG < MaxIU and ship:body:atm:sealevelpressure > 0.5 and not (ShipType = "Tanker") or CargoMass > MaxReEntryCargoThinAtmo and ship:body:atm:sealevelpressure < 0.5 and not (ShipType = "Tanker") {
                    ShowHomePage().
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    LogToFile("De-Orbit cancelled due to Cargo Overload").
                    set message1:text to "<b>Error: Too much Cargo onboard!</b>".
                    set message2:text to "<b>Current Cargo Mass: </b><color=yellow>" + round(CargoMass) + " kg</color>".
                    if ship:body:atm:sealevelpressure > 0.5 {
                        set message3:text to "<b>Max. Re-Entry Cargo Mass: </b><color=yellow>" + MaxReEntryCargoThickAtmo + "kg</color>".
                    }
                    if ship:body:atm:sealevelpressure < 0.5 {
                        set message3:text to "<b>Max. Re-Entry Cargo Mass: </b><color=yellow>" + MaxReEntryCargoThinAtmo + "kg</color>".
                    }
                    set message1:style:textcolor to yellow.
                    wait 3.
                    ClearInterfaceAndSteering().
                }
                else if CargoCG > MaxIU and CargoMass < MaxReEntryCargoThickAtmo and ship:body:atm:sealevelpressure > 0.5 {
                    ShowHomePage().
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    LogToFile("De-Orbit cancelled due to Cargo Center of Gravity").
                    set message1:text to "<b>Error: Center of Gravity too far forward!</b>".
                    set message2:text to "<b>Current Cargo CoG: </b><color=yellow>" + round(CargoCG) + " index units</color>".
                    set message3:text to "<b>Max. Re-Entry Cargo CoG: </b><color=yellow>" + MaxIU + " index units</color>".
                    set message1:style:textcolor to yellow.
                    wait 3.
                    ClearInterfaceAndSteering().
                }
                else if CargoCG > MaxIU and CargoMass > MaxReEntryCargoThickAtmo and ship:body:atm:sealevelpressure > 0.5 {
                    ShowHomePage().
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    LogToFile("De-Orbit cancelled due to Cargo Overload").
                    set message1:text to "<b>Error: Too much Cargo onboard!</b>".
                    set message2:text to "<b>Current Cargo: </b><color=yellow>" + round(CargoMass) + " kg & " + round(CargoCG) + " index units</color>".
                    set message3:text to "<b>Max. Re-Entry Cargo: </b><color=yellow>" + MaxReEntryCargoThickAtmo + " kg & " + MaxIU + " i. u.</color>".
                    set message1:style:textcolor to yellow.
                    wait 3.
                    ClearInterfaceAndSteering().
                }
                else if CargoCG > 5 * MaxIU and CargoMass < MaxReEntryCargoThinAtmo and ship:body:atm:sealevelpressure < 0.5 {
                    ShowHomePage().
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    LogToFile("De-Orbit cancelled due to Cargo Center of Gravity").
                    set message1:text to "<b>Error: Center of Gravity too far forward!</b>".
                    set message2:text to "<b>Current Cargo CoG: </b><color=yellow>" + round(CargoCG) + " index units</color>".
                    set message3:text to "<b>Max. Re-Entry Cargo CoG: </b><color=yellow>" + 5 * MaxIU + " index units</color>".
                    set message1:style:textcolor to yellow.
                    wait 3.
                    ClearInterfaceAndSteering().
                }
                else if CargoCG > 5 * MaxIU and CargoMass > MaxReEntryCargoThinAtmo and ship:body:atm:sealevelpressure < 0.5 {
                    ShowHomePage().
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    LogToFile("De-Orbit cancelled due to Cargo Overload").
                    set message1:text to "<b>Error: Too much Cargo onboard!</b>".
                    set message2:text to "<b>Current Cargo: </b><color=yellow>" + round(CargoMass) + " kg & " + round(CargoCG) + " index units</color>".
                    set message3:text to "<b>Max. Re-Entry Cargo: </b><color=yellow>" + MaxReEntryCargoThinAtmo + " kg & " + 5 * MaxIU + " i. u.</color>".
                    set message1:style:textcolor to yellow.
                    wait 3.
                    ClearInterfaceAndSteering().
                }
                else if cargo1text:text = "Open" {
                    ShowHomePage().
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    LogToFile("De-Orbit cancelled due to orbit requirements not fulfilled").
                    set message1:text to "<b>Error: Cargo Door still open!</b>".
                    set message2:text to "<b>Please close the Cargo Door and try again.</b>".
                    set message3:text to "<b></b>".
                    set message1:style:textcolor to yellow.
                    set message2:style:textcolor to yellow.
                    set message3:style:textcolor to yellow.
                    wait 3.
                    ClearInterfaceAndSteering().
                }
                else {
                    if ShipType = "Tanker" and CargoMass > MaxReEntryCargoThickAtmo and ship:body:atm:sealevelpressure > 0.5 or ShipType = "Tanker" and CargoMass > MaxReEntryCargoThinAtmo and ship:body:atm:sealevelpressure < 0.5 {
                        for res in tank:resources {
                            if res:name = "LiquidFuel" {
                                set RepositionLF to TRANSFERALL("LiquidFuel", Nose, Tank).
                                set RepositionLF:ACTIVE to TRUE.
                            }
                            if res:name = "LqdMethane" {
                                set RepositionLF to TRANSFERALL("LqdMethane", Nose, Tank).
                                set RepositionLF:ACTIVE to TRUE.
                            }
                            if res:name = "Oxidizer" {
                                set RepositionOxidizer to TRANSFERALL("Oxidizer", Nose, Tank).
                                set RepositionOxidizer:ACTIVE to TRUE.
                            }
                        }
                        until Nose:mass = Nose:drymass or CargoMass < MaxReEntryCargoThickAtmo and ship:body:atm:sealevelpressure > 0.5 or CargoMass < MaxReEntryCargoThinAtmo and ship:body:atm:sealevelpressure < 0.5 or RepositionOxidizer:STATUS = "Failed" or RepositionOxidizer:STATUS = "Finished" {
                            set message1:text to "<b>Transferring Fuel..</b>".
                            BackGroundUpdate().
                        }
                        set message1:text to "".
                        set CargoMass to ship:mass - ship:drymass.
                        if ShipType = "Tanker" and CargoMass > MaxReEntryCargoThickAtmo and ship:body:atm:sealevelpressure > 0.5 or ShipType = "Tanker" and CargoMass > MaxReEntryCargoThinAtmo and ship:body:atm:sealevelpressure < 0.5 {
                            ShowHomePage().
                            set textbox:style:bg to "starship_img/starship_main_square_bg".
                            LogToFile("De-Orbit cancelled due to Fuel Overload").
                            set message1:text to "<b>Error: Too much Fuel onboard!</b>".
                            set message2:text to "<b>Manually vent some fuel first..</b>".
                            set message1:style:textcolor to yellow.
                            wait 3.
                            ClearInterfaceAndSteering().
                            return.
                        }
                    }
                    set landlabel:style:textcolor to green.
                    set launchlabel:style:textcolor to grey.
                    set launchlabel:style:bg to "starship_img/starship_background".
                    set runningprogram to "Input".
                    if quickattitude2:pressed {
                        set quickattitude1:pressed to true.
                    }
                    if hasnode {
                        LogToFile("Existing Node removed").
                        remove nextnode.
                        wait until not (addons:tr:hasimpact).
                    }
                    if addons:tr:hasimpact {
                        set ErrorVector to ADDONS:TR:IMPACTPOS:POSITION - landingzone:POSITION.
                        LandingZoneFinder().
                        if LZFinderCancelled {
                            ClearInterfaceAndSteering().
                            return.
                        }
                        set LngLatErrorList to LngLatError().
                        if abs(LngLatErrorList[0]) > LongitudinalAcceptanceLimit or abs(LngLatErrorList[1]) > LateralAcceptanceLimit {
                            ShowHomePage().
                            set message1:text to "<b>Landingzone out of Range..   Slope:  </b>" + round(AvailableLandingSpots[3], 1) + "°".
                            set message2:text to "<b>Override Re-Entry?</b> (" + round(LngLatErrorList[0] / 1000, 2) + "km  " + round((LngLatErrorList[1] / 1000), 2) + "km)".
                            set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
                            set message1:style:textcolor to yellow.
                            set message2:style:textcolor to yellow.
                            set message3:style:textcolor to cyan.
                            set landlabel:style:textcolor to white.
                            InhibitButtons(0, 0, 0).
                            if confirm() {
                                LogToFile("Starting Re-Entry & Land Function").
                                ReEntryAndLand().
                            }
                            else {
                                LogToFile("Land Function cancelled").
                                ClearInterfaceAndSteering().
                                return.
                            }
                        }
                        else {
                            ShowHomePage().
                            set message1:text to aoa + "° <b>AoA Re-Entry</b>".
                            for var in LaunchSites:keys {
                                if BodyExists("Kerbin") {
                                    if LaunchSites[var] = setting1:text and ship:body = BODY("Kerbin") {
                                        set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + var + "</color>".
                                        break.
                                    }
                                    set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + round(landingzone:lat, 4) + "," + round(landingzone:lng, 4) + "</color>   <b>Slope:</b> <color=yellow>" + round(AvailableLandingSpots[3], 1) + "°</color>".
                                }
                                if BodyExists("Earth") {
                                    if LaunchSites[var] = setting1:text and ship:body = BODY("Earth") {
                                        set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + var + "</color>".
                                        break.
                                    }
                                    set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + round(landingzone:lat, 4) + "," + round(landingzone:lng, 4) + "</color>   <b>Slope:</b> <color=yellow>" + round(AvailableLandingSpots[3], 1) + "°</color>".
                                }
                            }
                            set message1:style:textcolor to white.
                            set message2:style:textcolor to white.
                            set message3:style:textcolor to cyan.
                            set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
                            set landlabel:style:textcolor to white.
                            InhibitButtons(0, 0, 0).
                            if confirm() {
                                LogToFile("Starting Re-Entry & Land Function").
                                ReEntryAndLand().
                            }
                            else {
                                LogToFile("Land Function cancelled").
                                ClearInterfaceAndSteering().
                            }
                        }
                    }
                    if not addons:tr:hasimpact and ship:body:atm:exists {
                        if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                            LogToFile("Land Function cancelled due to ship:status").
                            ClearInterfaceAndSteering().
                        }
                        else if ship:orbit:inclination > 60 and ship:orbit:inclination < 120 or ship:orbit:inclination < -60 and ship:orbit:inclination > -120 {
                            ShowHomePage().
                            LogToFile("Automatic De-Orbit burn not possible, inclination too high. Please de-orbit manually..").
                            set message1:text to "<b>Error: Inclination out of limits.. (> ±60°)</b>".
                            set message1:style:textcolor to yellow.
                            set message2:text to "<b>Please perform De-Orbit Burn manually!</b>".
                            set message2:style:textcolor to yellow.
                            set message3:text to "<b>Tip: </b>use Trajectories..".
                            set textbox:style:bg to "starship_img/starship_main_square_bg".
                            wait 3.
                            ClearInterfaceAndSteering().
                            return.
                        }
                        else if RSS and apoapsis > 600000 and ship:body:atm:sealevelpressure > 0.5 or not (RSS) and apoapsis > 250000 and ship:body:atm:sealevelpressure > 0.5 or RSS and apoapsis > 300000 and ship:body:atm:sealevelpressure < 0.5 or not (RSS) and apoapsis > 100000 and ship:body:atm:sealevelpressure < 0.5 or periapsis < ship:body:atm:height or abs(ship:orbit:inclination) + 2.5 < abs(setting1:text:split(",")[0]:toscalar(0)) {
                            ShowHomePage().
                            LogToFile("De-Orbit cancelled due to orbit requirements not fulfilled").
                            set message1:text to "<b>Automatic De-Orbit Requirements:</b>".
                            if ship:body:atm:sealevelpressure > 0.5 {
                                if RSS {
                                    set message2:text to "<b>Ap/Pe " + round(ship:body:atm:height / 1000) + "-500km   LZ latitude < Inclination</b>".
                                }
                                else {
                                    set message2:text to "<b>Ap/Pe " + round(ship:body:atm:height / 1000) + "-250km   LZ latitude < Inclination</b>".
                                }
                            }
                            if ship:body:atm:sealevelpressure < 0.5 {
                                if RSS {
                                    set message2:text to "<b>Ap/Pe " + round(ship:body:atm:height / 1000) + "-300km   LZ latitude < Inclination</b>".
                                }
                                else {
                                    set message2:text to "<b>Ap/Pe " + round(ship:body:atm:height / 1000) + "-100km   LZ latitude < Inclination</b>".
                                }
                            }
                            set message3:text to "<b>Modify orbit or perform manual de-orbit..</b>".
                            set message2:style:textcolor to yellow.
                            set message3:style:textcolor to white.
                            wait 3.
                            ClearInterfaceAndSteering().
                        }
                        else {
                            LandingZoneFinder().
                            if LZFinderCancelled {
                                ClearInterfaceAndSteering().
                                return.
                            }
                            set message1:text to "<b>Automatic De-Orbit & Land at:</b>".
                            for var in LaunchSites:keys {
                                if BodyExists("Kerbin") {
                                    if LaunchSites[var] = setting1:text and ship:body = BODY("Kerbin") {
                                        set message2:text to "<b><color=yellow>" + var + "</color></b>".
                                        break.
                                    }
                                    set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + round(landingzone:lat, 4) + "," + round(landingzone:lng, 4) + "</color>   <b>Slope:</b> <color=yellow>" + round(AvailableLandingSpots[3], 1) + "°</color>".
                                }
                                if BodyExists("Earth") {
                                    if LaunchSites[var] = setting1:text and ship:body = BODY("Earth") {
                                        set message2:text to "<b><color=yellow>" + var + "</color></b>".
                                        break.
                                    }
                                    set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + round(landingzone:lat, 4) + "," + round(landingzone:lng, 4) + "</color>   <b>Slope:</b> <color=yellow>" + round(AvailableLandingSpots[3], 1) + "°</color>".
                                }
                            }
                            set message3:style:textcolor to cyan.
                            set message3:text to "<b>Confirm <color=white>or</color> Cancel?</b>".
                            set execute:text to "<b>CONFIRM</b>".
                            InhibitButtons(0, 0, 0).
                            if confirm() {}
                            else {
                                set execute:text to "<b>EXECUTE</b>".
                                ClearInterfaceAndSteering().
                                set settingsbutton:pressed to true.
                                return.
                            }
                            set execute:text to "<b>EXECUTE</b>".
                            set message3:text to "".

                            if ship:body:atm:sealevelpressure < 0.5 {
                                if RSS {
                                    set MinFuel to 35000 + (CargoMass / 150000 * 200000).
                                    set MaxFuel to MinFuel + CargoMass + 75000.
                                }
                                else if KSRSS {
                                    set MinFuel to max(10000 + (CargoMass / 100000 * 40000), CargoMass - 25000).
                                    set MaxFuel to MinFuel + CargoMass + 25000.
                                }
                                else {
                                    set MinFuel to max(10000 + (CargoMass / 75000 * 15000), CargoMass - 25000).
                                    set MaxFuel to MinFuel + CargoMass + 25000.
                                }
                                print "Min Fuel for safe re-entry: " + round(MinFuel).
                                print "Max Fuel for safe re-entry: " + round(MaxFuel).
                                print "Fuel on board: " + round(LFShip * FuelUnitsToKg).
                                if LFShip * FuelUnitsToKg < MinFuel {
                                    LogToFile("Automatic De-Orbit burn not possible, not enough fuel for a safe re-entry..").
                                    set message1:text to "<b>Error: Not enough Fuel on Board..</b>".
                                    set message1:style:textcolor to yellow.
                                    set message2:text to "<b>Min. Fuel: </b>" + round(MinFuel / 1000, 1) + "t  (<b>FOB: </b>" + round((LFShip * FuelUnitsToKg) / 1000, 1) + "t)".
                                    set message2:style:textcolor to yellow.
                                    set message3:text to "".
                                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                                    wait 3.
                                    ClearInterfaceAndSteering().
                                    return.
                                }
                            }

                            if LFShip > FuelVentCutOffValue and ship:body:atm:sealevelpressure > 0.5 or LFShip * FuelUnitsToKg > MaxFuel and ship:body:atm:sealevelpressure < 0.5 {
                                ShowHomePage().
                                set drainBegin to LFShip.
                                set landlabel:style:textcolor to white.
                                if ship:body:atm:sealevelpressure > 0.5 {
                                    set message1:text to "<b>Required Fuel Venting:</b>  " + timeSpanCalculator((LFShip - FuelVentCutOffValue) / VentRate).
                                    set message2:text to "<b>Max. Fuel Mass: </b>" + round((FuelVentCutOffValue * FuelUnitsToKg) / 1000, 1) + "t  (<b>FOB: </b>" + round((LFShip * FuelUnitsToKg) / 1000, 1) + "t)".
                                }
                                else {
                                    set message1:text to "<b>Required Fuel Venting:</b>  " + timeSpanCalculator((LFShip - MaxFuel / FuelUnitsToKg) / VentRate).
                                    set message2:text to "<b>Max. Fuel Mass: </b>" + round(MaxFuel / 1000, 1) + "t  (<b>FOB: </b>" + round((LFShip * FuelUnitsToKg) / 1000, 1) + "t)".
                                }
                                set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
                                set message3:style:textcolor to cyan.
                                InhibitButtons(0, 0, 0).
                                if confirm() {
                                    if KUniverse:activevessel = vessel(ship:name) {}
                                    else {
                                        set KUniverse:activevessel to vessel(ship:name).
                                    }
                                    LogToFile("Start Venting").
                                    set landlabel:style:textcolor to green.
                                    InhibitButtons(0, 1, 0).
                                    sas on.
                                    rcs on.
                                    set runningprogram to "Venting Fuel..".
                                    HideEngineToggles(1).
                                    ToggleHeaderTank(0).
                                    sCMNTank:activate.
                                    lock throttle to 0.
                                    set message1:text to "<b>Fuel Vent Progress:</b>".
                                    set message2:text to "".
                                    set message3:text to "".
                                    set message3:style:textcolor to white.
                                    set VentRateSet to false.
                                    until cancelconfirmed or LFShip < FuelVentCutOffValue and ship:body:atm:sealevelpressure > 0.5 or LFShip * FuelUnitsToKg < MaxFuel and ship:body:atm:sealevelpressure < 0.5 or runningprogram = "Input" {
                                        if not cancelconfirmed {
                                            if KUniverse:activevessel = vessel(ship:name) {}
                                            else {
                                                ShutDownAllEngines().
                                                LogToFile("Stop Venting").
                                                ClearInterfaceAndSteering().
                                                return.
                                            }
                                            if not VentRateSet {
                                                set fuelVal1 to LFShip.
                                                set stTime to time:seconds.
                                                when stTime + 3 < time:seconds then {set fuelVal2 to LFShip. set VentRate to (fuelVal1-fuelVal2)/(time:seconds-stTime).}
                                                set VentRateSet to true.
                                            }
                                            if ship:body:atm:sealevelpressure > 0.5 {
                                                set message2:text to round((((drainBegin - FuelVentCutOffValue) - (LFShip - FuelVentCutOffValue)) / (LFcap - (LFcap - drainBegin) - FuelVentCutOffValue)) * 100, 1):tostring + "% Complete".
                                                set message3:text to "<b>Time Remaining:</b> " + timeSpanCalculator((LFShip - FuelVentCutOffValue) / VentRate).
                                            }
                                            else {
                                                set message2:text to round((((drainBegin - MaxFuel / FuelUnitsToKg) - (LFShip - MaxFuel / FuelUnitsToKg)) / (LFcap - (LFcap - drainBegin) - MaxFuel / FuelUnitsToKg)) * 100, 1):tostring + "% Complete".
                                                set message3:text to "<b>Time Remaining:</b> " + timeSpanCalculator((LFShip - MaxFuel / FuelUnitsToKg) / VentRate).
                                            }
                                            BackGroundUpdate().
                                        }
                                        clearScreen.
                                        print LFShip + " / " + FuelVentCutOffValue.
                                    }
                                    ShutDownAllEngines().
                                    ToggleHeaderTank(1).
                                    rcs off.
                                    LogToFile("Stop Venting").
                                    if kuniverse:timewarp:warp > 0 {
                                        set kuniverse:timewarp:warp to 0.
                                        until kuniverse:timewarp:warp = 0 {}
                                        wait 1.
                                    }
                                    HideEngineToggles(0).
                                    set message1:text to "".
                                    set message2:text to "".
                                    set message3:text to "".
                                    if cancelconfirmed {
                                        ShutDownAllEngines().
                                        HideEngineToggles(0).
                                        LogToFile("Venting stopped by user").
                                        set runningprogram to "None".
                                        ClearInterfaceAndSteering().
                                    }
                                }
                                else {
                                    ShutDownAllEngines().
                                    HideEngineToggles(0).
                                    LogToFile("Venting cancelled by user").
                                    ClearInterfaceAndSteering().
                                }
                            }
                            if LFShip < FuelVentCutOffValue + 0.01 and ship:body:atm:sealevelpressure > 0.5 or LFShip * FuelUnitsToKg < MaxFuel + 0.01 and ship:body:atm:sealevelpressure < 0.5 {
                                set runningprogram to "Input".
                                wait 0.1.
                                if KUniverse:activevessel = vessel(ship:name) {}
                                else {
                                    set KUniverse:activevessel to vessel(ship:name).
                                    wait 3.
                                }
                                ShowHomePage().
                                LandingZoneFinder().
                                if LZFinderCancelled {
                                    ClearInterfaceAndSteering().
                                    return.
                                }
                                InhibitButtons(1,1,1).
                                LogToFile("Calculating De-Orbit Burn").
                                set landlabel:style:textcolor to white.
                                set message1:text to "<b>Looking for suitable Re-Entry Trajectory..</b>".
                                set message2:text to "".
                                set message3:text to "".
                                set message1:style:textcolor to white.
                                set message2:style:textcolor to white.
                                set TimeToBurn to CalculateDeOrbitBurn(10).
                                if TimeToBurn = 0 {
                                    set message1:text to "<b>Error: No burn found in the next 31 days..</b>".
                                    set message1:style:textcolor to yellow.
                                    set message2:text to "<b>Try again later..</b>".
                                    set message2:style:textcolor to yellow.
                                    set message3:text to "".
                                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                                    wait 3.
                                    ClearInterfaceAndSteering().
                                    return.
                                }
                                set deorbitburnstarttime to timestamp(time:seconds + TimeToBurn).
                                set ProgradeVelocity to DeOrbitVelocity().
                                if ProgradeVelocity = 0 {
                                    set message1:text to "<b>Error: Not passing overhead the LZ..</b>".
                                    set message1:style:textcolor to yellow.
                                    set message2:text to "<b>Try again later..</b>".
                                    set message2:style:textcolor to yellow.
                                    set message3:text to "".
                                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                                    wait 3.
                                    ClearInterfaceAndSteering().
                                    return.
                                }
                                ShowHomePage().
                                if addons:tr:hasimpact {
                                    if (landingzone:position - addons:tr:impactpos:position):mag - (body:radius*reDobMarginDeg*constant:pi/180)^2 > LateralAcceptanceLimit {
                                        LogToFile("Automatic De-Orbit burn not possible, target too far away from estimated impact").
                                        set message1:text to "<b>Error: Impact Position out of tolerances..</b>".
                                        set message1:style:textcolor to yellow.
                                        set message2:text to "<b>De-orbit manually or try again..</b>".
                                        set message2:style:textcolor to yellow.
                                        set message3:text to "".
                                        set textbox:style:bg to "starship_img/starship_main_square_bg".
                                        wait 3.
                                        ClearInterfaceAndSteering().
                                        return.
                                    }.
                                }
                                
                                PerformBurn(deorbitburnstarttime, ProgradeVelocity, 0, 0, "DeOrbit").
                                ReEntryAndLand().
                            }
                        }
                    }
                    else {
                        LogToFile("Land Function Stopped").
                        ClearInterfaceAndSteering().
                    }
                }
            }
            else if not (ship:body:atm:exists) {
                ShowHomePage().
                SetPlanetData().
                if RSS {
                    set MinFuel to 135000 + (CargoMass / 150000 * 95000).
                    set MaxFuel to 900000.
                    if LFShip * FuelUnitsToKg > 600000 {
                        set SafeAltOverLZ to 10000 + (MaxFuel - 600000) / 1000 * 30.
                    }
                }
                else if KSRSS {
                    set MinFuel to 35000 + (CargoMass / 100000 * 40000).
                    set MaxFuel to 135000.
                    if LFShip * FuelUnitsToKg > 90000 {
                        set SafeAltOverLZ to 5000 + (MaxFuel - 90000) / 1000 * 30.
                    }
                }
                else {
                    set MinFuel to 20000 + (CargoMass / 75000 * 42500)..
                    set MaxFuel to 69000.
                    if LFShip * FuelUnitsToKg > 34500 {
                        set SafeAltOverLZ to 2500 + (MaxFuel - 34500) / 1000 * 30.
                    }
                }
                print "Min Fuel for safe landing: " + round(MinFuel).
                print "Max Fuel for safe landing: " + round(MaxFuel).
                print "Fuel on board: " + round(LFShip * FuelUnitsToKg).
                if LFShip * FuelUnitsToKg < MinFuel {
                    LogToFile("Automatic De-Orbit burn not possible, not enough fuel for a safe landing..").
                    set message1:text to "<b>Error: Not enough Fuel on Board..</b>".
                    set message1:style:textcolor to yellow.
                    set message2:text to "<b>Min. Fuel: </b>" + round(MinFuel / 1000, 1) + "t  (<b>FOB: </b>" + round((LFShip * FuelUnitsToKg) / 1000, 1) + "t)".
                    set message2:style:textcolor to yellow.
                    set message3:text to "".
                    set textbox:style:bg to "starship_img/starship_main_square_bg".
                    wait 3.
                    ClearInterfaceAndSteering().
                    return.
                }

                if LFShip * FuelUnitsToKg > MaxFuel {
                    ShowHomePage().
                    set drainBegin to LFShip.
                    set landlabel:style:textcolor to white.
                    set message1:text to "<b>Required Fuel Venting:</b>  " + timeSpanCalculator((LFShip - MaxFuel / FuelUnitsToKg) / VentRate).
                    print LFShip - MaxFuel / FuelUnitsToKg.
                    print (LFShip - MaxFuel / FuelUnitsToKg) / VentRate.
                    set message2:text to "<b>Max. Fuel Mass: </b>" + round(MaxFuel / 1000, 1) + "t  (<b>FOB: </b>" + round((LFShip * FuelUnitsToKg) / 1000, 1) + "t)".
                    set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
                    set message3:style:textcolor to cyan.
                    InhibitButtons(0, 0, 0).
                    if confirm() {
                        if KUniverse:activevessel = vessel(ship:name) {}
                        else {
                            set KUniverse:activevessel to vessel(ship:name).
                        }
                        LogToFile("Start Venting").
                        set landlabel:style:textcolor to green.
                        InhibitButtons(0, 1, 0).
                        sas on.
                        rcs on.
                        set runningprogram to "Venting Fuel..".
                        ToggleHeaderTank(0).
                        HideEngineToggles(1).
                        sCMNTank:activate.
                        lock throttle to 0.
                        set message1:text to "<b>Fuel Vent Progress:</b>".
                        set message2:text to "".
                        set message3:text to "".
                        set message3:style:textcolor to white.
                        until cancelconfirmed or LFShip * FuelUnitsToKg < MaxFuel or runningprogram = "Input" {
                            if not cancelconfirmed {
                                if KUniverse:activevessel = vessel(ship:name) {}
                                else {
                                    ShutDownAllEngines().
                                    LogToFile("Stop Venting").
                                    ClearInterfaceAndSteering().
                                    return.
                                }
                                set message2:text to round((((drainBegin - MaxFuel / FuelUnitsToKg) - (LFShip - MaxFuel / FuelUnitsToKg)) / (LFcap - (LFcap - drainBegin) - MaxFuel / FuelUnitsToKg)) * 100, 1):tostring + "% Complete".
                                set message3:text to "<b>Time Remaining:</b> " + timeSpanCalculator((LFShip - MaxFuel / FuelUnitsToKg) / VentRate).
                                BackGroundUpdate().
                            }
                        }
                        ShutDownAllEngines().
                        ToggleHeaderTank(1).
                        rcs off.
                        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
                        LogToFile("Stop Venting").
                        HideEngineToggles(0).
                        set message1:text to "".
                        set message2:text to "".
                        set message3:text to "".
                        if cancelconfirmed {
                            ShutDownAllEngines().
                            HideEngineToggles(0).
                            LogToFile("Venting stopped by user").
                            set runningprogram to "None".
                            ClearInterfaceAndSteering().
                        }
                    }
                    else {
                        ShutDownAllEngines().
                        HideEngineToggles(0).
                        LogToFile("Venting cancelled by user").
                        ClearInterfaceAndSteering().
                    }
                }
                if cargo1text:text = "Open" {
                    ShowHomePage().
                    LogToFile("De-Orbit cancelled due to orbit requirements not fulfilled").
                    set message1:text to "<b>Error: Cargo Door still open!</b>".
                    set message2:text to "<b>Please close the Cargo Door and try again.</b>".
                    set message3:text to "<b></b>".
                    set message1:style:textcolor to yellow.
                    set message2:style:textcolor to yellow.
                    set message3:style:textcolor to yellow.
                    wait 3.
                    ClearInterfaceAndSteering().
                }
                else if LFShip * FuelUnitsToKg < MaxFuel {
                    set landlabel:style:textcolor to green.
                    set launchlabel:style:textcolor to grey.
                    set launchlabel:style:bg to "starship_img/starship_background".
                    set runningprogram to "Input".
                    if quickattitude2:pressed {
                        set quickattitude1:pressed to true.
                    }
                    if hasnode {
                        LogToFile("Existing Node removed").
                        remove nextnode.
                        wait 0.1.
                    }
                    if addons:tr:hasimpact {
                        set ErrorVector to ADDONS:TR:IMPACTPOS:POSITION - landingzone:POSITION.
                        LandingZoneFinder().
                        if LZFinderCancelled {
                            ClearInterfaceAndSteering().
                            return.
                        }
                        set LngLatErrorList to LngLatError().
                        if RSS {
                            set LongitudinalAcceptanceLimit to 350000.
                            set LateralAcceptanceLimit to 10000.
                        }
                        else {
                            set LongitudinalAcceptanceLimit to 100000.
                            set LateralAcceptanceLimit to 5000.
                        }
                        if abs(LngLatErrorList[0]) > LongitudinalAcceptanceLimit or abs(LngLatErrorList[1]) > LateralAcceptanceLimit {
                            ShowHomePage().
                            set message1:text to "<b>Landingzone out of Range..   Slope:  </b>" + round(AvailableLandingSpots[3], 1) + "°".
                            set message2:text to "<b>Override Re-Entry?</b> (" + round(LngLatErrorList[0] / 1000, 2) + "km  " + round((LngLatErrorList[1] / 1000), 2) + "km)".
                            set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
                            set message1:style:textcolor to yellow.
                            set message2:style:textcolor to yellow.
                            set message3:style:textcolor to cyan.
                            set landlabel:style:textcolor to white.
                            InhibitButtons(0, 0, 0).
                            if confirm() {
                                LogToFile("Starting Land w/o Atmosphere Function").
                                LandwithoutAtmo().
                            }
                            else {
                                LogToFile("Land Function cancelled").
                                ClearInterfaceAndSteering().
                                return.
                            }
                        }
                        else {
                            ShowHomePage().
                            set message1:text to "<b>Automatic De-Orbit and Landing:</b>".
                            set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + round(landingzone:lat, 4) + "," + round(landingzone:lng, 4) + "</color>   <b>Slope:</b> <color=yellow>" + round(AvailableLandingSpots[3], 1) + "°</color>".
                            set message1:style:textcolor to white.
                            set message2:style:textcolor to white.
                            set message3:style:textcolor to cyan.
                            set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
                            set landlabel:style:textcolor to white.
                            InhibitButtons(0, 0, 0).
                            if confirm() {
                                LogToFile("Starting Land without Atmo Function").
                                LandwithoutAtmo().
                            }
                            else {
                                LogToFile("Land Function cancelled").
                                ClearInterfaceAndSteering().
                            }
                        }
                    }
                    if not addons:tr:hasimpact {
                        if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                            LogToFile("Land Function cancelled due to ship:status").
                            ClearInterfaceAndSteering().
                        }
                        else if apoapsis < 0 or apoapsis > 200000 or abs(ship:orbit:inclination) + 20 < abs(setting1:text:split(",")[0]:toscalar(0)) {
                            ShowHomePage().
                            LogToFile("De-Orbit cancelled due to orbit requirements not fulfilled").
                            set message1:text to "<b>Automatic De-Orbit Requirements:</b>".
                            set message2:text to "<b>Max Ap 200km  &  LZ Lat. < Inclination + 20°</b>".
                            set message3:text to "<b>Modify orbit or perform manual de-orbit..</b>".
                            set message2:style:textcolor to yellow.
                            set message3:style:textcolor to white.
                            wait 3.
                            ClearInterfaceAndSteering().
                        }
                        else {
                            LandingZoneFinder().
                            if LZFinderCancelled {
                                ClearInterfaceAndSteering().
                                return.
                            }
                            set message1:text to "<b>Automatic De-Orbit & Land at:</b>".
                            set message2:text to "<b>Landing Zone:</b>  <color=yellow>" + round(landingzone:lat, 4) + "," + round(landingzone:lng, 4) + "</color>   <b>Slope:</b> <color=yellow>" + round(AvailableLandingSpots[3], 1) + "°</color>".
                            set message3:style:textcolor to cyan.
                            set message3:text to "<b>Confirm <color=white>or</color> Cancel?</b>".
                            set execute:text to "<b>CONFIRM</b>".
                            InhibitButtons(0, 0, 0).
                            if confirm() {

                            }
                            else {
                                set execute:text to "<b>EXECUTE</b>".
                                ClearInterfaceAndSteering().
                                set settingsbutton:pressed to true.
                                return.
                            }
                            set execute:text to "<b>EXECUTE</b>".
                            set message3:text to "".
                            set runningprogram to "Input".
                            if KUniverse:activevessel = vessel(ship:name) {}
                            else {
                                set KUniverse:activevessel to vessel(ship:name).
                                wait 3.
                            }
                            ShowHomePage().
                            LandingZoneFinder().
                            if LZFinderCancelled {
                                ClearInterfaceAndSteering().
                                return.
                            }
                            InhibitButtons(1,1,1).
                            LogToFile("Calculating De-Orbit Burn").
                            set landlabel:style:textcolor to white.
                            set message1:text to "<b>Looking for suitable Re-Entry Trajectory..</b>".
                            set message2:text to "".
                            set message3:text to "".
                            set message1:style:textcolor to white.
                            set message2:style:textcolor to white.
                            if ship:orbit:inclination > 60 or ship:orbit:inclination < -60 {
                                LogToFile("Automatic De-Orbit burn not possible, inclination too high. Please de-orbit manually..").
                                set message1:text to "<b>Error: Inclination too high.. (> ±60°)</b>".
                                set message1:style:textcolor to yellow.
                                set message2:text to "<b>Please De-orbit manually..</b>".
                                set message2:style:textcolor to yellow.
                                set message3:text to "".
                                set textbox:style:bg to "starship_img/starship_main_square_bg".
                                wait 3.
                                ClearInterfaceAndSteering().
                                return.
                            }
                            set TimeToBurn to CalculateDeOrbitBurn(10).
                                if TimeToBurn = 0 {
                                    ClearInterfaceAndSteering().
                                    return.
                                }
                            set deorbitburnstarttime to timestamp(time:seconds + TimeToBurn).
                            set Burnlist to DeOrbitVelocity().
                            set ProgradeVelocity to Burnlist[0].
                            set NormalVelocity to Burnlist[1].
                            set AltitudeOverLZ to Burnlist[2].
                            if ProgradeVelocity = 0 {
                                set message1:text to "<b>Error: Not passing overhead the LZ..</b>".
                                set message1:style:textcolor to yellow.
                                set message2:text to "<b>Try again later..</b>".
                                set message2:style:textcolor to yellow.
                                set textbox:style:bg to "starship_img/starship_main_square_bg".
                                wait 3.
                                ClearInterfaceAndSteering().
                                return.
                            }
                            else {
                                ShowHomePage().
                                PerformBurn(deorbitburnstarttime, ProgradeVelocity, NormalVelocity, 0, "DeOrbit").
                                LandwithoutAtmo().
                            }
                        }
                    }
                }
            }
            else {
                ShowHomePage().
                LogToFile("Land Function Stopped").
                set message1:text to "<b>De-Orbit & Landing Cancelled.</b>".
                set message1:style:textcolor to yellow.
                set message2:text to "<b>This program only works on planets with atmo..</b>".
                set message2:style:textcolor to yellow.
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                set message3:text to "".
                wait 3.
                ClearInterfaceAndSteering().
            }
        }
        else if ShipType = "Expendable" or ShipType = "Depot" {
            ShowHomePage().
            LogToFile("Land Function Stopped").
            set message1:text to "<b>De-Orbit & Landing Cancelled.</b>".
            set message1:style:textcolor to yellow.
            set message2:text to "<b>This Ship is not fitted for recovery..</b>".
            set message2:style:textcolor to yellow.
            set textbox:style:bg to "starship_img/starship_main_square_bg".
            set message3:text to "".
            wait 3.
            ClearInterfaceAndSteering().
        }
    }
}.



g:show().
if showTelemetry sTelemetry:show().


if addons:tr:available and not startup {
    if Career():canmakenodes = true and Career():candoactions = true and Career():patchlimit > 0 {
        InhibitButtons(0, 1, 1).
        SetRadarAltitude().
        set runningprogram to "None".
        if homeconnection:isconnected {
            if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                if L:haskey("Tooltips") {
                    if L["Tooltips"] = true {
                        set setting2:pressed to true.
                    }
                    else {
                        set setting2:pressed to false.
                    }
                }
                if L:haskey("Launch Inclination") {
                    set setting3:text to (L["Launch Inclination"] + "°").
                }
                else {
                    set setting3:text to ("0°").
                }
                if L:haskey("Log Data") {
                    if L["Log Data"] = true {
                        set quicksetting3:pressed to true.
                    }
                }
                if L:haskey("ObeyHideUI") {
                    if L["ObeyHideUI"] = true {
                        set quicksetting4:pressed to true.
                    }
                    else set quicksetting4:pressed to false.
                }
                if L:haskey("Auto-Stack") {
                    if L["Auto-Stack"] = true {
                        set quicksetting1:pressed to true.
                    }
                }
                if L:haskey("Landing Coordinates") {
                    set LandingCoords to L["Landing Coordinates"].
                    set setting1:text to LandingCoords.
                }
                else {
                    set LandingCoords to DefaultLaunchSite.
                    set setting1:text to LandingCoords.
                }
                if L:haskey("CPU_SPD") {
                    if L["CPU_SPD"] = "800" {
                        set quicksetting2:pressed to true.
                    }
                    else {
                        set quicksetting2:pressed to true.
                        set quicksetting2:pressed to false.
                    }
                }
                else {
                    set quicksetting2:pressed to true.
                    set quicksetting2:pressed to false.
                    set quicksetting2:pressed to true.
                }
                //if L:haskey("ArmsHeight") {
                //    set ArmsHeight to L["ArmsHeight"].
                //}
            }
            else {
                set L to lexicon().
                set L["Landing Coordinates"] to DefaultLaunchSite.
                set LandingCoords to DefaultLaunchSite.
                set setting1:text to LandingCoords.
                writejson(L, "0:/settings.json").
            }
        }
        else {
            set LandingCoords to DefaultLaunchSite.
            set setting1:text to LandingCoords.
        }
        set LandingCoords to LandingCoords:split(",").
        set landingzone to latlng(LandingCoords[0]:toscalar, LandingCoords[1]:toscalar).
        if setting1:text = "-0.0972,-74.5577" {
            set TargetLZPicker:index to 2.
        }
        else if setting1:text = "-6.5604,-143.95" {
            set TargetLZPicker:index to 3.
        }
        else if setting1:text = "45.2896,136.11" {
            set TargetLZPicker:index to 4.
        }
        else if setting1:text = "20.6622,-146.4603" {
            set TargetLZPicker:index to 5.
        }
        else {
            set TargetLZPicker:index to 0.
        }
        if kuniverse:activevessel = ship {
            set addons:tr:descentmodes to list(true, true, true, true).
            set addons:tr:descentgrades to list(false, false, false, false).
            set addons:tr:descentangles to DescentAngles.
            ADDONS:TR:SETTARGET(landingzone).
        }
        if LIGHTS {set quickstatus2:pressed to true.}
        if GEAR {set quickstatus3:pressed to true.}

        if not (FLflap = "false") {
            if FLflap:getmodule("ModuleSEPControlSurface"):GetField("Deploy") = true {
                set quickstatus1:pressed to true.
            }
        }
        if panels {
            set quickcargo2:pressed to true.
        }
        if SLEngines[0]:hassuffix("activate") and VACEngines[0]:hassuffix("activate") {
            if SLEngines[0]:ignition = true and VACEngines[0]:ignition = true {
                set quickengine2:pressed to true.
                set quickengine3:pressed to true.
            }
            else if SLEngines[0]:ignition = true {
                set quickengine2:pressed to true.
            }
            else if VACEngines[0]:ignition = true {
                set quickengine3:pressed to true.
            }
        }
        else {
            ShutDownAllEngines().
        }
        
        if Boosterconnected {
            HideEngineToggles(1).
        }
        else {
            HideEngineToggles(0).
        }
        if ShipType = "Cargo" {
            cargobutton:show().
            if nose:name:contains("SEP.23.SHIP.CARGO") {
                set Watchdog to nose:PARTSNAMED("SEP.23.SHIP.CARGO").
                if Watchdog:length = 0 {
                    set Watchdog to nose:PARTSNAMED(("SEP.23.SHIP.CARGO (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
                }
                else {
                    set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
                }
            }
            Watchdog:activate().
        }
		if ShipType = "Block1" {
            set cargo1text:text to "Closed".
            set Watchdog to SHIP:PARTSNAMED("SEP.24.SHIP.NOSECONE").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.24.SHIP.NOSECONE (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block1Cargo" {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.24.SHIP.CARGO").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.24.SHIP.CARGO (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block1CargoExp" {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.24.SHIP.CARGO.EXP").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.24.SHIP.CARGO.EXP (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block1PEZExp" {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.24.SHIP.PEZ.EXP").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.24.SHIP.PEZ.EXP (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block1PEZ" {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.24.SHIP.PEZ").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.24.SHIP.PEZ (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block2PEZ" and SHIP:PARTSNAMED("FNB.BL2.NC"):length = 0 {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.25.SHIP.PEZ").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.25.SHIP.PEZ (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        } else if ShipType = "Block2PEZ" {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("FNB.BL2.NC").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("FNB.BL2.NC (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block2Cargo" {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.25.SHIP.CARGO").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.25.SHIP.CARGO (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block3PEZ" and ship:partsnamed("SEP.26.SHIP.PEZ"):length > 0 {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.26.SHIP.PEZ").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.26.SHIP.PEZ (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block3Cargo" and ship:partsnamed("SEP.26.SHIP.Cargo"):length > 0 {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.26.SHIP.Cargo").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.26.SHIP.Cargo (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block3PEZ" and ship:partsnamed("FNB.BL3.NC"):length > 0 {
            set cargo1text:text to "Closed".
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("FNB.BL3.NC").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("FNB.BL3.NC (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Crew" {
            cargobutton:show().
            set Watchdog to SHIP:PARTSNAMED("SEP.23.SHIP.CREW").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.23.SHIP.CREW (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Tanker" {
            set cargo1text:text to "Closed".
            set Watchdog to SHIP:PARTSNAMED("SEP.23.SHIP.TANKER").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.23.SHIP.TANKER (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Expendable" {
            set cargo1text:text to "Closed".
            set Watchdog to SHIP:PARTSNAMED("SEP.23.SHIP.CARGO.EXP").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.23.SHIP.CARGO.EXP (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Block1Exp" {
            set cargo1text:text to "Closed".
            set Watchdog to SHIP:PARTSNAMED("SEP.24.SHIP.NOSECONE.EXP").
            if Watchdog:length = 0 {
                set Watchdog to SHIP:PARTSNAMED(("SEP.24.SHIP.NOSECONE.EXP (" + ship:name + ")"))[0]:getmodule("kOSProcessor").
            }
            else {
                set Watchdog to Watchdog[0]:getmodule("kOSProcessor").
            }
            Watchdog:activate().
        }
        if ShipType = "Depot" {
            set cargo1text:text to "Closed".
        }
        SetShipBGPage().
    }
    else {
        print "Upgrade of KSC facilities required!".
        print "Interface Disabled..".
        LogToFile("Upgrade of KSC facilities required! Interface Disabled..").
        InhibitButtons(1, 1, 1).
        ShowButtons(0).
        ShowHomePage().
        set message1:text to "<b>Please upgrade your KSC facilities..</b>".
        set message2:text to "<b>needs: makenodes, candoactions & patchlimit > 0</b>".
        set message3:text to "<b>Interface has been disabled!</b>".
        set message1:style:textcolor to red.
        set message2:style:textcolor to yellow.
        set message3:style:textcolor to grey.
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        set runningprogram to "Self-Test Failed".
        updatestatusbar().
    }
    set avionics to 0.
    if Career():canmakenodes = true {set avionics to avionics + 1.}
    if Career():candoactions = true {set avionics to avionics + 1.}
    if Career():patchlimit > 0 {set avionics to avionics + 1.}
    if avionics < 3 {
        set message22:text to "          AVNCS " + avionics + "/3".
        set message22:style:textcolor to yellow.
        set message22:style:bg to "starship_img/starship_chip_yellow".
    }
    else {
        set message22:text to "          AVNCS 3/3".
        set message22:style:textcolor to white.
        set message22:style:bg to "starship_img/starship_chip".
    }
    updatestatusbar().
    SteeringManager:RESETTODEFAULT().
    clearvecdraws().
    if ship:status = "FLYING" and eta:apoapsis < eta:periapsis and altitude < body:atm:height - 5000 and alt:radar > 1000 or ship:status = "SUB_ORBITAL" and eta:apoapsis < eta:periapsis and altitude < body:atm:height - 5000 and alt:radar > 1000 and ship:body:atm:exists {
        if ship:mass - ship:drymass > 12 and not (RSS) or ship:mass - ship:drymass > 30 and RSS {
            Launch().
        }
    }
    if InsertionPlanned and periapsis < apoapsis*0.9 and apoapsis > body:atm:height and not ship:status = "PRE_LAUNCH" and not ship:status = "LANDED" or (ship:status = "FLYING" or ship:status = "SUB_ORBITAL") and periapsis < body:atm:height and eta:apoapsis < eta:periapsis and not deorbited
            InsertionBurn().
    else if InsertionPlanned and periapsis > body:atm:height set InsertionPlanned to false.
    if ship:status = "FLYING" and eta:periapsis < eta:apoapsis and alt:radar > 1000 or ship:status = "SUB_ORBITAL" and eta:periapsis < eta:apoapsis and alt:radar > 1000 {
        if ship:body:atm:exists {
            ReEntryAndLand().
        }
        else {
            LandwithoutAtmo().
        }
    }
    if SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length = 0 and SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE"):length = 0 and alt:radar < 1000 and ship:mass - ship:drymass < 5 and quicksetting1:pressed and not (RSS) {
        LandAtOLM().
        if not (TargetOLM = "False") {
            if Vessel(TargetOLM):PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length > 0  and Vessel(TargetOLM):PARTSNAMED("SEP.25.BOOSTER.CORE"):length > 0 {
                if defined watchdog {
                    Watchdog:deactivate().
                }
                wait 3.
                Tank:getmodule("ModuleDockingNode"):SETFIELD("docking acquire force", 200).
                HUDTEXT("Stacking Starship and Booster..", 15, 2, 20, green, false).
                when alt:radar < 1000 and ship:mass - ship:drymass < 50 and SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length = 0  and SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE"):length = 0 then {
                    sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (4 * Scale) + ",0.25")).
                    wait 4 * Scale.
                    if SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length = 0  and SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE"):length = 0 {
                        sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (3 * Scale) + ",0.25")).
                        wait 4 * Scale.
                        preserve.
                    }
                }
                until SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length > 0 and SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE"):length > 0  and alt:radar < 1000 and ship:mass - ship:drymass < 50 {
                    BackGroundUpdate().
                    wait 0.001.
                }
                if ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
                    set OnOrbitalMount to True.
                    set OLM to ship:partstitled("Starship Orbital Launch Mount")[0].
                    set OLM:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
                    set TowerBase to ship:partstitled("Starship Orbital Launch Integration Tower Base")[0].
                    set TowerCore to ship:partstitled("Starship Orbital Launch Integration Tower Core")[0].
                    //set TowerTop to ship:partstitled("Starship Orbital Launch Integration Tower Rooftop")[0].
                    set SQD to ship:partstitled("Starship Quick Disconnect Arm")[0].
                    set SteelPlate to ship:partstitled("Water Cooled Steel Plate")[0].
                    Set Mechazilla to ship:partsnamed("SLE.SS.OLIT.MZ")[0].
                    if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Extension") {
                        SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Extension").
                    }
                } else if ship:partsnamed("OLM.B2"):length > 0 {
                    set OnOrbitalMount to True.
                    set OLM to ship:partsnamed("OLM.B2")[0].
                    set OLM:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
                    set Mechazilla to ship:partsnamed("PadB.Chopsticks")[0].
                    set TowerCore to ship:partsnamed("OLIT.2")[0].
                    if ship:partsnamed("Sqd.2"):length > 0 {
                        set SQD to ship:partsnamed("Sqd.2")[0].
                    }
                    set SteelPlate to ship:partsnamed("OLM.B2")[0].
                    set PadB to true.
                    if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Extension") {
                        SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Extension").
                    }
                }
                
                HUDTEXT("Starship Re-stacked! Rebooting..", 5, 2, 20, green, false).
                wait 1.
                reboot.
            }
        }
    }
    VehicleSelfCheck().
    set startup to true.
}
else if not startup {
    print "Trajectories mod required!".
    print "Interface Disabled..".
    LogToFile("Trajectories mod required! Interface Disabled..").
    InhibitButtons(1, 1, 1).
    ShowButtons(0).
    ShowHomePage().
    set message1:text to "<b>Trajectories Mod not found!</b>".
    set message2:text to "<b>Trajectories is a requirement..</b>".
    set message3:text to "<b>Interface has been disabled!</b>".
    set message1:style:textcolor to red.
    set message2:style:textcolor to yellow.
    set message3:style:textcolor to grey.
    set textbox:style:bg to "starship_img/starship_main_square_bg".
    set runningprogram to "Self-Test Failed".
    updatestatusbar().
    set startup to true.
}


if Boosterconnected or RadarAlt > 100 or airspeed > 2 {
    sStaticFire:hide().
    sHAFT:hide().
    sHAFTAp:hide().
} 
if not Boosterconnected {
    bStaticFire:hide().
}

WHEN runningprogram = "None" THEN {
    BackGroundUpdate().
    preserve.
}

wait until exit.
LogToFile("Closing GUI").
g:dispose().
shutdown.



function InhibitButtons {
    parameter pagebuttons.
    parameter executebutton.
    parameter cancelbutton.
    
    if pagebuttons {
        set attitudebutton:style:bg to "starship_img/starship_attitude_inhibited".
        set attitudebutton:style:on:bg to "starship_img/starship_attitude_inhibited".
        set attitudebutton:style:hover:bg to "starship_img/starship_attitude_inhibited_hover".
        set attitudebutton:style:hover_on:bg to "starship_img/starship_attitude_inhibited_hover".
        set attitudebutton:style:active:bg to "starship_img/starship_attitude_inhibited_active".
        set attitudebutton:style:active_on:bg to "starship_img/starship_attitude_inhibited_active".
        set cargobutton:style:bg to "starship_img/starship_cargo_inhibited".
        set cargobutton:style:on:bg to "starship_img/starship_cargo_inhibited".
        set cargobutton:style:hover:bg to "starship_img/starship_cargo_inhibited_hover".
        set cargobutton:style:hover_on:bg to "starship_img/starship_cargo_inhibited_hover".
        set cargobutton:style:active:bg to "starship_img/starship_cargo_inhibited_active".
        set cargobutton:style:active_on:bg to "starship_img/starship_cargo_inhibited_active".
        set settingsbutton:style:bg to "starship_img/starship_settings_inhibited".
        set settingsbutton:style:on:bg to "starship_img/starship_settings_inhibited".
        set settingsbutton:style:hover:bg to "starship_img/starship_settings_inhibited_hover".
        set settingsbutton:style:hover_on:bg to "starship_img/starship_settings_inhibited_hover".
        set settingsbutton:style:active:bg to "starship_img/starship_settings_inhibited_active".
        set settingsbutton:style:active_on:bg to "starship_img/starship_settings_inhibited_active".
        set attitudebutton:tooltip to "Attitude Page inhibited".
        set cargobutton:tooltip to "Cargo Page inhibited".
        set settingsbutton:tooltip to "Settings Page inhibited".
        set InhibitPages to 1.}
    if not pagebuttons {
        set attitudebutton:style:bg to "starship_img/starship_attitude".
        set attitudebutton:style:on:bg to "starship_img/starship_attitude_on".
        set attitudebutton:style:hover:bg to "starship_img/starship_attitude_hover".
        set attitudebutton:style:hover_on:bg to "starship_img/starship_attitude_on".
        set attitudebutton:style:active:bg to "starship_img/starship_attitude_hover".
        set attitudebutton:style:active_on:bg to "starship_img/starship_attitude_hover".
        set cargobutton:style:bg to "starship_img/starship_cargo".
        set cargobutton:style:on:bg to "starship_img/starship_cargo_on".
        set cargobutton:style:hover:bg to "starship_img/starship_cargo_hover".
        set cargobutton:style:hover_on:bg to "starship_img/starship_cargo_on".
        set cargobutton:style:active:bg to "starship_img/starship_cargo_hover".
        set cargobutton:style:active_on:bg to "starship_img/starship_cargo_hover".
        set settingsbutton:style:bg to "starship_img/starship_settings".
        set settingsbutton:style:on:bg to "starship_img/starship_settings_on".
        set settingsbutton:style:hover:bg to "starship_img/starship_settings_hover".
        set settingsbutton:style:hover_on:bg to "starship_img/starship_settings_on".
        set settingsbutton:style:active:bg to "starship_img/starship_settings_hover".
        set settingsbutton:style:active_on:bg to "starship_img/starship_settings_hover".
        set attitudebutton:tooltip to "Manual Attitude Control Page (Landing armed @ 10km Radar Altitude)".
        set cargobutton:tooltip to "Cargo Page".
        set settingsbutton:tooltip to "Settings Page".
        set InhibitPages to 0.}

    if executebutton {   
        set execute:style:textcolor to grey.
        set execute:style:hover:bg to "starship_img/starship_background".
        set execute:style:active:bg to "starship_img/starship_background".
        set execute:style:hover:textcolor to grey.
        set execute:tooltip to "Execute inhibited".
        set InhibitExecute to 1.}
    if not executebutton {
        set execute:style:textcolor to cyan.
        set execute:style:hover:bg to "starship_img/starship_background_light".
        set execute:style:active:bg to "starship_img/starship_background_light".
        set execute:style:hover:textcolor to white.
        set execute:tooltip to "Execute selected Maneuver".
        set InhibitExecute to 0.}
    if cancelbutton {
        set cancel:style:textcolor to grey.
        set cancel:style:hover:bg to "starship_img/starship_background".
        set cancel:style:active:bg to "starship_img/starship_background".
        set cancel:style:hover:textcolor to grey.
        set cancel:tooltip to "Cancel inhibited".
        set InhibitCancel to 1.}
    if not cancelbutton {
        set cancel:style:textcolor to cyan.
        set cancel:style:hover:bg to "starship_img/starship_background_light".
        set cancel:style:active:bg to "starship_img/starship_background_light".
        set cancel:style:hover:textcolor to white.
        set cancel:tooltip to "Cancel selected Maneuver".
        set InhibitCancel to 0.}
}



//--------------Launch Program--------------------------------//



function Launch {
    if not AbortLaunchInProgress and not LaunchComplete {
        print "Launch1".
        set PreLaunchStuffDone to true.
        set waitingTime to 4.5*Scale.
        set engNumber to 6.
        set runningEngines to list(0,1,2,3,4,5).
        SetLoadDistances(ship, "default").
        set LaunchButtonIsRunning to true.
        if fullAuto g:hide().
        set landingzone to latlng(0, 0).
        mainbox:showonly(flightstack).
        if hasnode {
            remove nextnode.
            wait 0.001.
        }
        set launchlabel:style:textcolor to green.
        set message1:style:textcolor to white.
        set message2:style:textcolor to white.
        set message3:style:textcolor to white.
        set landlabel:style:textcolor to grey.
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        HideEngineToggles(1).
        SetRadarAltitude().
        set BurnDuration to 0.
        set TargetError to 0.
        LogToFile("Launch Program Started").
        set runningprogram to "Launch".
        IgnitionChancesOpen:hide().
        ShowButtons(0).
        sas off.
        rcs off.
        setflaps(0, 0, 0, 20).
        if ship:name:contains("OrbitalLaunchMount") {
            set ship:name to ("Starship " + ShipType).
        }
        list targets in shiplist.
        RenameShip().
        SaveToSettings("Ship Name", ship:name).

        set targetincl to setting3:text:split("°")[0]:toscalar(0).
        set LaunchData to LAZcalc_init(targetap, targetincl).
        print "Target Inc: " + round(setting3:text:split("°")[0]:toscalar(0)).

        if not (TargetShip = 0) {
            set target to TargetShip.
            local testHeading to heading(LAZcalc(LaunchData), 0):vector.
            local targetHeading to vxcl(up:vector, target:velocity:orbit).
            print "Heading difference: " + vang(testHeading, targetHeading).
            if vang(testHeading, targetHeading) > 15 {
                set targetincl to -targetincl.
                set LaunchData to LAZcalc_init(targetap, targetincl).
                print "Changing Launch Inclination to depart southbound!".
                print " ".
            }
        }
        print "Target Inc: " + round(setting3:text:split("°")[0]:toscalar(0)).
        

        if RSS {
            set LaunchElev to altitude - 108.384.
            set TimeFromLaunchToOrbit to LaunchTimeSpanInSeconds + 24 * CargoMass / MaxCargoToOrbit.
            set BoosterAp to 94000 + (cos(targetincl) * 3000) + 12000 * CargoMass / MaxCargoToOrbit.
            set turnAltitude to 280.
            if ShipType = "Depot" {
                set BoosterAp to 106000 + (cos(targetincl) * 3000).
                set turnAltitude to 750.
                set TimeFromLaunchToOrbit to LaunchTimeSpanInSeconds + 45.
            }
            set insPID to PIDLOOP(0.6, 0, 0.25, -8, 8).
            set vSpeedPID to PIDLOOP(0.3, 0.0005, 0.12, -10, 10).
            set BoosterThrottleDownAlt to 1800.
        }
        else if KSRSS {
            set LaunchElev to altitude - 67.74.
            set TimeFromLaunchToOrbit to LaunchTimeSpanInSeconds + 16 * CargoMass / MaxCargoToOrbit.
            set BoosterAp to 65000 + (cos(targetincl) * 1500) + 4000 * CargoMass / MaxCargoToOrbit.
            if ShipType = "Depot" or CargoMass > 64000 {
                set BoosterAp to 69000 + (cos(targetincl) * 1500).
                set TimeFromLaunchToOrbit to LaunchTimeSpanInSeconds + 38.
            }
            set insPID to PIDLOOP(0.6, 0, 0.25, -8, 8).
            set vSpeedPID to PIDLOOP(0.3, 0.0002, 0.1, -10, 10).
            set BoosterThrottleDownAlt to 1700.
        }
        else {
            set LaunchElev to altitude - 67.74.
            set TimeFromLaunchToOrbit to LaunchTimeSpanInSeconds + 14 * CargoMass / MaxCargoToOrbit.
            set BoosterAp to 48000 + (cos(targetincl) * 1000) + 4000 * CargoMass / MaxCargoToOrbit.
            if ShipType = "Depot" {
                set BoosterAp to 52200 + (cos(targetincl) * 1000).
                set TimeFromLaunchToOrbit to LaunchTimeSpanInSeconds + 30.
            }
            set insPID to PIDLOOP(0.6, 0, 0.25, -8, 8).
            set vSpeedPID to PIDLOOP(0.3, 0.0002, 0.08, -10, 10).
            set BoosterThrottleDownAlt to 1600.
        }
        set insPID:setpoint to 0.
        set vSpeedPID:setpoint to 0.
        set ins_ref_ap to BoosterAp.
        set ins_ref_fpa to 40.
        print "2".

        set myAzimuth to LAZcalc(LaunchData).
        set LaunchRollVector to heading(mod(myAzimuth - 270, 360),0):vector.
        if vang(north:vector, LaunchRollVector) > 270 {
            set LaunchRollVector to -LaunchRollVector.
        }
        set saveLRV to LaunchRollVector.
        //set lv to vecdraw(v(0, 0, 0), LaunchRollVector, green, "LaunchRollVector", 35, true, 0.005, true, true).

        if OnOrbitalMount {
            print "3".
            if not BoosterSingleEngines {
                until BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All Engines" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Outer Twenty" {
                    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                    wait 0.01.
                }
            }
            InhibitButtons(1, 1, 0).
            set cancel:text to "<b>ABORT</b>".
            set cancel:style:textcolor to red.
            if RSS {
                if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,10,97.5,true").
                else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,10,97.5,true").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaPushers,0,2,20,true").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaStabilizers,0").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaHeight,5,0.65").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "ExtendMechazillaRails").
            }
            else {
                if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,10,97.5,true").
                else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,10,97.5,true").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaPushers,0,2,12.5,true").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaStabilizers,0").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaHeight,2.5,0.65").
                sendMessage(Processor(volume("OrbitalLaunchMount")), "ExtendMechazillaRails").
            }
            set x to time:seconds + TMinusCountdown - 3.
            print "4".
            until x < time:seconds or cancelconfirmed {
                set message1:text to "<b>All Systems:               <color=green>GO</color></b>".
                set message3:text to "<b>Time to Ignition:         </b>" + round(x - time:seconds) + "<b> seconds</b>".
                if not BGUisRunning {
                    BackGroundUpdate().
                }
                if x - time:seconds > 5 {
                    set message2:text to "<b>Stage 0/Mechazilla:    <color=yellow>Disconnecting..</color></b>".
                }
                else {
                    set message2:text to "<b>Booster/Ship:             <color=green>Start-Up Confirmed..</color></b>".
                }
                if not PadB {
                    if x - time:seconds < 9 {
                        print time:seconds-x.
                        for k in list(OLM) {
                            if k:hasmodule("ModuleEnginesFX") {
                                if k:getmodule("ModuleEnginesFX"):hasevent("activate engine") {
                                    k:getmodule("ModuleEnginesFX"):doevent("activate engine").
                                }
                            }
                            if k:hasmodule("ModuleEnginesRF") {
                                if k:getmodule("ModuleEnginesRF"):hasevent("activate engine") {
                                    k:getmodule("ModuleEnginesRF"):doevent("activate engine").
                                }
                            }
                        }
                    }
                    if x - time:seconds < 3 {
                        for p in list(SteelPlate) {
                            if p:hasmodule("ModuleEnginesFX") {
                                if P:getmodule("ModuleEnginesFX"):hasevent("activate engine") {
                                    p:getmodule("ModuleEnginesFX"):doevent("activate engine").
                                }
                            }
                            if p:hasmodule("ModuleEnginesRF") {
                                if p:getmodule("ModuleEnginesRF"):hasevent("activate engine") {
                                    p:getmodule("ModuleEnginesRF"):doevent("activate engine").
                                }
                            }
                        }
                    }
                }
                else {
                    if x - time:seconds < 13 {
                        print time:seconds-x.
                        if OLM:getmodulebyindex(DSSmod):hasevent("activate Dss") {
                            OLM:getmodulebyindex(DSSmod):doevent("activate Dss").
                        }
                    }
                    if x - time:seconds < 7 {
                        if OLM:getmodulebyindex(Trenchmod):hasevent("activate engine") {
                            OLM:getmodulebyindex(Trenchmod):doevent("activate engine").
                        }
                    }
                    if x - time:seconds < 4 {
                        if OLM:getmodulebyindex(TopDeckmod):hasevent("activate engine") {
                            OLM:getmodulebyindex(TopDeckmod):doevent("activate engine").
                        }
                    }
                }
            }
            if cancelconfirmed {
                if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,10,97.5,false").
                else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,10,97.5,false").
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers,0,0.25," + (0.7 * Scale) + ",false")).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaStabilizers," + maxstabengage)).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + 6*Scale + ",0.8")).
                sendMessage(Processor(volume("OrbitalLaunchMount")), "RetractMechazillaRails").
                set message3:text to "".
                if time:seconds > x - 1 {
                    set t to time:seconds.
                    if PadB {
                        if OLM:getmodulebyindex(DSSmod):hasevent("shutdown DSS") {
                            OLM:getmodulebyindex(DSSmod):doevent("shutdown DSS").
                        }
                        if OLM:getmodulebyindex(Trenchmod):hasevent("shutdown engine") {
                            OLM:getmodulebyindex(Trenchmod):doevent("shutdown engine").
                        }
                        if OLM:getmodulebyindex(TopDeckmod):hasevent("shutdown engine") {
                            OLM:getmodulebyindex(TopDeckmod):doevent("shutdown engine").
                        }
                    } else {
                        for x in list(OLM,SteelPlate) {
                            if x:hasmodule("ModuleEnginesFX") {
                                if x:getmodule("ModuleEnginesFX"):hasevent("shutdown engine") {
                                    x:getmodule("ModuleEnginesFX"):doevent("shutdown engine").
                                }
                            }
                            if x:hasmodule("ModuleEnginesRF") {
                                if x:getmodule("ModuleEnginesRF"):hasevent("shutdown engine") {
                                    x:getmodule("ModuleEnginesRF"):doevent("shutdown engine").
                                }
                            }
                        }
                    }
                    until time:seconds > t + 31 {
                        SendPing().
                        set message1:text to "<b><color=yellow>ABORT IN PROGRESS..</color></b>".
                        set message2:text to "<b>Please standby..</b> (" + round(t + 31 - time:seconds) + "s)".
                        if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Extension") {
                            SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Extension").
                        }
                    }
                }
                ClearInterfaceAndSteering().
                if not BoosterSingleEngines {
                    until BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All Engines" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Outer Twenty" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All" {
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                        wait 0.01.
                    }
                }
                if fullAuto g:show().
                return.
            }
        }

        if RadarAlt < 120 {
            for resBooster in bCH4Tank[0]:resources {
                if resBooster:name = "Oxidizer" or resBooster:name = "LqdMethane" or resBooster:name = "LiquidFuel" {
                    set resBooster:enabled to true.
                }
            }
            if BoosterType:contains("Block3") {
                for resBooster in bLOXTank[0]:resources {
                    if resBooster:name = "Oxidizer" {
                        set resBooster:enabled to true.
                    }
                }
                if SHIP:PARTSNAMED("Block.3.AFT"):length > 0 
                    for resBooster in HSR[0]:resources {
                        if resBooster:name = "LqdMethane" or resBooster:name = "LiquidFuel" {
                            set resBooster:enabled to true.
                        }
                    }
                else if SHIP:PARTSNAMED("FNB.BL3.BOOSTERAFT"):length > 0 
                    for resBooster in bFWDDome[0]:resources {
                        if resBooster:name = "LqdMethane" or resBooster:name = "LiquidFuel" {
                            set resBooster:enabled to true.
                        }
                    }
                for resBooster in BoosterCore[0]:resources {
                    if resBooster:name = "Oxidizer" {
                        set resBooster:enabled to true.
                    }
                }
            }
            for resShip in Tank:resources {
                if resShip:name = "Oxidizer" or resShip:name = "LqdMethane" or resShip:name = "LiquidFuel" {
                    set resShip:enabled to true.
                }
            }
            if hastarget {
                print " ".
                print "Target LNG at Launch: " + round(target:geoposition:lng, 1).
                print "Time at Launch: " + timestamp(time:seconds + 2.5):full.
                print "Actual Distance: " + round((target:position - ship:position):mag / 1000, 1).
            }
            if not BoosterType:contains("Block3") {
                set EngineStartTime to time:seconds.
                if PadB lock throttle to 0 + min(0.5,(time:seconds-EngineStartTime)*1.1).
                else lock throttle to 0.5.
                if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).

                wait 0.02. 

                if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleEnginesFX"):doaction("activate engine", true).
                else {
                    for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") {
                        if random() < LOIgnCha/100 eng:activate.
                    }
                }
                if PadB if OLM:getmodulebyindex(Plumemod):hasevent("activate engine") {
                    OLM:getmodulebyindex(Plumemod):doevent("activate engine").
                }

                set EngineStartTime to time:seconds.
                set message1:text to "<b>Ignition Sequence</b>".
                set message2:text to "<b>Expected Engine Count:</b>    13".
                set message3:text to "<b>Engine throttle:     </b>" + round(throttle * 100) + "%".
                wait 1.

                if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true). 
                else {
                    set x to 0.
                    for eng in BoosterSingleEnginesRB {
                        if x = 3 or x = 7 or x = 11 or x = 15  or x = 19 {}
                        else if eng:hassuffix("activate") if random() < LOIgnCha/100 eng:activate.
                        set x to x + 1.
                    }
                    set inactiveEng to List(7,11,15,19,24).
                }
                set message2:text to "<b>Expected Engine Count:</b>    28".
                if PadB lock throttle to 0.5 + min(0.25,(time:seconds-EngineStartTime-1)).
                wait 0.4.

                //last 5 outer ignition
                set message2:text to "<b>Expected Engine Count:</b>    33".
                if BoosterSingleEngines {
                    set x to 0.
                    for eng in BoosterSingleEnginesRB {
                        if eng:hassuffix("activate") if x = 3 or x = 7 or x = 11 or x = 15 or x = 19 if random() < LOIgnCha/100 eng:activate.
                        set x to x + 1.
                    }
                }


                wait 0.1.
                if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Retraction") {
                    SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Retraction").
                }
                if not BoosterType:contains("Block3") and ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 BoosterCore[0]:activate.
                wait 1.
                        
                print time:seconds-x.

                until time:seconds - EngineStartTime > 3.5 or cancelconfirmed {
                    set message3:text to "<b>Engine throttle up:  </b>" + round(throttle * 100) + "%".
                    set message1:text to "<b>Clamps Release in:   </b>" + round(-time:seconds + EngineStartTime + 3.9, 1) + "<b> seconds</b>".
                    lock throttle to 0.5 + 0.27 * (time:seconds - EngineStartTime - 2.5) / 1.

                    BackGroundUpdate().
                }
            }
            else {
                print time:seconds-x.
                set EngineStartTime to time:seconds.
                lock throttle to 0 + min(0.8,(time:seconds-EngineStartTime)*1.1).
                set message1:text to "<b>Ignition Sequence</b>".
                set message2:text to "<b>Expected Engine Count:</b>    0".
                set message3:text to "<b>Engine throttle:     </b>" + round(throttle * 100) + "%".
                if not BoosterSingleEngines BoosterEngines[0]:activate.
                else {
                    for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:activate.
                    if BoosterSingleEnginesRB[0]:hassuffix("activate") BoosterSingleEnginesRB[0]:activate.
                    if BoosterSingleEnginesRB[2]:hassuffix("activate") BoosterSingleEnginesRB[2]:activate.
                    if BoosterSingleEnginesRB[4]:hassuffix("activate") BoosterSingleEnginesRB[4]:activate.
                    if BoosterSingleEnginesRB[6]:hassuffix("activate") BoosterSingleEnginesRB[6]:activate.
                    if BoosterSingleEnginesRB[8]:hassuffix("activate") BoosterSingleEnginesRB[8]:activate.
                    if BoosterSingleEnginesRB[10]:hassuffix("activate") BoosterSingleEnginesRB[10]:activate.
                    if BoosterSingleEnginesRB[12]:hassuffix("activate") BoosterSingleEnginesRB[12]:activate.
                    if BoosterSingleEnginesRB[14]:hassuffix("activate") BoosterSingleEnginesRB[14]:activate.
                    if BoosterSingleEnginesRB[16]:hassuffix("activate") BoosterSingleEnginesRB[16]:activate.
                    if BoosterSingleEnginesRB[18]:hassuffix("activate") BoosterSingleEnginesRB[18]:activate.
                    if BoosterSingleEnginesRB[1]:hassuffix("activate") BoosterSingleEnginesRB[1]:activate.
                    if BoosterSingleEnginesRB[3]:hassuffix("activate") BoosterSingleEnginesRB[3]:activate.
                    if BoosterSingleEnginesRB[5]:hassuffix("activate") BoosterSingleEnginesRB[5]:activate.
                    if BoosterSingleEnginesRB[7]:hassuffix("activate") BoosterSingleEnginesRB[7]:activate.
                    if BoosterSingleEnginesRB[9]:hassuffix("activate") BoosterSingleEnginesRB[9]:activate.
                    if BoosterSingleEnginesRB[11]:hassuffix("activate") BoosterSingleEnginesRB[11]:activate.
                    if BoosterSingleEnginesRB[13]:hassuffix("activate") BoosterSingleEnginesRB[13]:activate.
                    if BoosterSingleEnginesRB[15]:hassuffix("activate") BoosterSingleEnginesRB[15]:activate.
                    if BoosterSingleEnginesRB[17]:hassuffix("activate") BoosterSingleEnginesRB[17]:activate.
                    if BoosterSingleEnginesRB[19]:hassuffix("activate") BoosterSingleEnginesRB[19]:activate.
                }
                set message1:text to "<b>Ignition Sequence</b>".
                set message2:text to "<b>Expected Engine Count:</b>    33".
                set message3:text to "<b>Engine throttle:     </b>" + round(throttle * 100) + "%".
                
                if PadB if OLM:getmodulebyindex(Plumemod):hasevent("activate engine") {
                    OLM:getmodulebyindex(Plumemod):doevent("activate engine").
                }
                wait 1.5.
                if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Retraction") {
                    SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Retraction").
                }
                print time:seconds-x.
            }
            if HideGUI g:hide().
            print "---___---".
            
            set message1:text to "".
            set message3:text to "<b>Engine throttle up:  </b>" + round(throttle * 100) + "%".
            set message2:text to "<b>Clamps Releasing..</b>".
            if cancelconfirmed {
                if not BoosterSingleEngines BoosterEngines[0]:shutdown.
                else {
                    for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
                    for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:shutdown.
                }
                if not BoosterType:contains("Block3") and ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 BoosterCore[0]:shutdown.
                if not BoosterSingleEngines {
                    until BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All Engines" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Outer Twenty" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All" {
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                        wait 0.01.
                    }
                }
                if PadB {
                    if OLM:getmodulebyindex(DSSmod):hasevent("shutdown DSS") {
                        OLM:getmodulebyindex(DSSmod):doevent("shutdown DSS").
                    }
                    if OLM:getmodulebyindex(Trenchmod):hasevent("shutdown engine") {
                        OLM:getmodulebyindex(Trenchmod):doevent("shutdown engine").
                    }
                    if OLM:getmodulebyindex(TopDeckmod):hasevent("shutdown engine") {
                        OLM:getmodulebyindex(TopDeckmod):doevent("shutdown engine").
                    }
                } else {
                    for x in list(OLM,SteelPlate) {
                        if x:hasmodule("ModuleEnginesFX") {
                            if x:getmodule("ModuleEnginesFX"):hasevent("shutdown engine") {
                                x:getmodule("ModuleEnginesFX"):doevent("shutdown engine").
                            }
                        }
                        if x:hasmodule("ModuleEnginesRF") {
                            if x:getmodule("ModuleEnginesRF"):hasevent("shutdown engine") {
                                x:getmodule("ModuleEnginesRF"):doevent("shutdown engine").
                            }
                        }
                    }
                }
                if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Extension") {
                    SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Extension").
                }
                if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,10,97.5,false").
                else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,10,97.5,false").
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers,0,0.25," + (0.7 * Scale) + ",false")).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaStabilizers," + maxstabengage)).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + 6*Scale + ",0.8")).
                sendMessage(Processor(volume("OrbitalLaunchMount")), "RetractMechazillaRails").
                ClearInterfaceAndSteering().
                if fullAuto g:show().
                return.
            }
            if not PadB set StackMass to ship:mass - OLM:Mass - TowerBase:mass - TowerCore:mass - Mechazilla:mass.
            else set StackMass to ship:mass - OLM:Mass - TowerCore:mass - Mechazilla:mass.
            lock throttle to 0.8.
            wait 0.1.
            
            if BoosterSingleEngines {
                set ActiveRC to 0. set ActiveRB to 0.
                for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") if eng:thrust > 85 set ActiveRC to ActiveRC + 1.
                for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") if eng:thrust > 85 set ActiveRB to ActiveRB + 1.
                lock bLiftOffThrust to ActiveRB * BoosterSingleEnginesRB[0]:thrust  + ActiveRC * BoosterSingleEnginesRC[0]:thrust.
            } 
            else lock bLiftOffThrust to BoosterEngines[0]:thrust.
            wait 0.1.
            if bLiftOffThrust > StackMass * Planet1G * 1.4 and bLiftOffThrust < StackMass * Planet1G * 2 {}
            else {
                lock throttle to 0.85. 
                print(round(bLiftOffThrust, 2) + "<" + round(StackMass * Planet1G * 1.4, 2)).
                wait 0.01.}
            set message3:text to "<b>Engine throttle up:  </b>" + round(throttle * 100) + "%".
            if bLiftOffThrust > StackMass * Planet1G * 1.37 and bLiftOffThrust < StackMass * Planet1G * 2 {}
            else {
                lock throttle to 0.9. 
                print(round(bLiftOffThrust, 2) + "<" + round(StackMass * Planet1G * 1.37, 2)).
                wait 0.01.}
            set message3:text to "<b>Engine throttle up:  </b>" + round(throttle * 100) + "%".
            if bLiftOffThrust > StackMass * Planet1G * 1.34 and bLiftOffThrust < StackMass * Planet1G * 2 {}
            else {
                lock throttle to 0.95. 
                print(round(bLiftOffThrust, 2) + "<" + round(StackMass * Planet1G * 1.34, 2)).
                wait 0.01.}
            set message3:text to "<b>Engine throttle up:  </b>" + round(throttle * 100) + "%".
            if bLiftOffThrust > StackMass * Planet1G * 1.3 and bLiftOffThrust < StackMass * Planet1G * 2 {}
            else {
                lock throttle to 1. 
                print(round(bLiftOffThrust, 2) + "<" + round(StackMass * Planet1G * 1.3, 2)).
                wait 0.01.}
            set message3:text to "<b>Engine throttle up:  </b>" + round(throttle * 100) + "%".
            if bLiftOffThrust > StackMass * Planet1G * 1.24 and bLiftOffThrust < StackMass * Planet1G * 2 {}
            //if 1=1 {}
            else {
                print(round(bLiftOffThrust, 2) + "<" + round(StackMass * Planet1G * 1.24, 2)).
                g:show().
                set message1:text to "<b>Launch Abort: </b>Thrust anomaly!".
                set message2:text to "<b>Thrust Range: </b>" + round(StackMass * Planet1G * 1.24) + "kN - " + round(StackMass * Planet1G * 2) + "kN".
                set message3:text to "<b>Actual Thrust: </b>" + round(bLiftOffThrust) + "kN".
                lock throttle to 0.
                unlock bLiftOffThrust.
                if not BoosterSingleEngines BoosterEngines[0]:shutdown.
                else {
                    for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
                    for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:shutdown.
                }
                if not BoosterType:contains("Block3") and ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 BoosterCore[0]:shutdown.
                if not BoosterSingleEngines {
                    until BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All Engines" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Outer Twenty" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "All" {
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                        wait 0.01.
                    }
                }
                sendMessage(Processor(volume("OrbitalLaunchMount")), "RetractMechazillaRails").
                set message1:style:textcolor to yellow.
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                wait 3.
                if PadB {
                    if OLM:getmodulebyindex(DSSmod):hasevent("shutdown DSS") {
                        OLM:getmodulebyindex(DSSmod):doevent("shutdown DSS").
                    }
                    if OLM:getmodulebyindex(Trenchmod):hasevent("shutdown engine") {
                        OLM:getmodulebyindex(Trenchmod):doevent("shutdown engine").
                    }
                    if OLM:getmodulebyindex(TopDeckmod):hasevent("shutdown engine") {
                        OLM:getmodulebyindex(TopDeckmod):doevent("shutdown engine").
                    }
                } else {
                    for x in list(OLM,SteelPlate) {
                        if x:hasmodule("ModuleEnginesFX") {
                            if x:getmodule("ModuleEnginesFX"):hasevent("shutdown engine") {
                                x:getmodule("ModuleEnginesFX"):doevent("shutdown engine").
                            }
                        }
                        if x:hasmodule("ModuleEnginesRF") {
                            if x:getmodule("ModuleEnginesRF"):hasevent("shutdown engine") {
                                x:getmodule("ModuleEnginesRF"):doevent("shutdown engine").
                            }
                        }
                    }
                }
                if SQD:getmodule("ModuleSLESequentialAnimate"):hasevent("Full Extension") {
                    SQD:getmodule("ModuleSLESequentialAnimate"):DOEVENT("Full Extension").
                }
                if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,10,97.5,false").
                else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,10,97.5,false").
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers,0,0.25," + (0.7 * Scale) + ",false")).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaStabilizers," + maxstabengage)).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + 6*Scale + ",0.8")).
                ClearInterfaceAndSteering().
                if fullAuto g:show().
                return.
            }
            print "___---___".
            if bLiftOffThrust/(StackMass * Planet1G) < 1.3 set lowTWR to true.
            unlock bLiftOffThrust.
            if not BoosterType:contains("Block3") and ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 BoosterCore[0]:shutdown.
            wait 0.01.
            if BoosterSingleEngines set SteeringManager:rollts to 5.
            else set SteeringManager:rollts to 4.
            if BoosterSingleEngines set steeringManager:rolltorquefactor to 2*Scale. 
            else set steeringManager:rolltorquefactor to 5.5.  
            set SteeringManager:ROLLCONTROLANGLERANGE to 10.
            set steeringManager:pitchpid:kd to 0.4.
            set steeringManager:pitchpid:ki to 0.4.
            set steeringManager:yawpid:kd to 0.4.
            set steeringManager:yawpid:ki to 0.4.
            set steeringManager:rollpid:ki to 0.3.
            set steeringManager:rollpid:kd to 0.5.
            set LaunchRollVector to facing:topvector.
            if ShipType = "Cargo" or ShipType = "Tanker" or ShipType = "Block1Cargo" or ShipType = "Block1CargoExp" or ShipType = "Block1PEZExp" {
                InhibitButtons(1, 1, 1).
            }
            if OnOrbitalMount {
                sendMessage(Processor(volume("OrbitalLaunchMount")), "LiftOff").
            }
            if ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
                if OLM:getmodule("ModuleDockingNode"):hasevent("undock") {
                    OLM:getmodule("ModuleDockingNode"):doevent("undock").
                }
            }
            else {
                OLM:getmodule("LaunchClamp"):DoEvent("release clamp").
            }
            if SHIP:PARTSNAMED("SEP.23.BOOSTER.CLUSTER"):length > 0 or SHIP:PARTSNAMED("SEP.25.BOOSTER.CLUSTER"):length > 0 or SHIP:PARTSNAMED("SEP.26.BOOSTER.CLUSTER"):length > 0 {
                if BoosterEngines[0]:getmodule("ModuleDockingNode"):hasevent("undock") {
                    BoosterEngines[0]:getmodule("ModuleDockingNode"):doevent("undock").
                }
            }
            set OnOrbitalMount to False.
            if defined LaunchTime {
                LogToFile("Lift-Off! Time difference from Launch-to-Rendezvous-Time to Lift-off: " + timeSpanCalculator(time:seconds - LaunchTime - 16)).
            }
            else {
                LogToFile("Lift-Off!").
            }
            set LiftOffTime to time:seconds.
            wait 0.1.
            if ship:partstitled("Starship Orbital Launch Mount"):length > 0 or ship:partstitled("Starship Orbital Launch Mount 2"):length > 0 {
                lock throttle to 0.
                set message1:text to "<b>Launch Abort: </b>Clamps Failure!".
                set message2:text to "<b>Please refuel (tower page) and try again..</b>".
                set message3:text to "<b></b>".
                set message1:style:textcolor to yellow.
                set textbox:style:bg to "starship_img/starship_main_square_bg".
                HUDTEXT("Clamp Failure! Please refuel (tower page) and try again..", 10, 2, 20, red, false).
                wait 3.
                if PadB {
                    if OLM:getmodulebyindex(DSSmod):hasevent("shutdown DSS") {
                        OLM:getmodulebyindex(DSSmod):doevent("shutdown DSS").
                    }
                    if OLM:getmodulebyindex(Trenchmod):hasevent("shutdown engine") {
                        OLM:getmodulebyindex(Trenchmod):doevent("shutdown engine").
                    }
                    if OLM:getmodulebyindex(TopDeckmod):hasevent("shutdown engine") {
                        OLM:getmodulebyindex(TopDeckmod):doevent("shutdown engine").
                    }
                } else {
                    for x in list(OLM,SteelPlate) {
                        if x:hasmodule("ModuleEnginesFX") {
                            if x:getmodule("ModuleEnginesFX"):hasevent("shutdown engine") {
                                x:getmodule("ModuleEnginesFX"):doevent("shutdown engine").
                            }
                        }
                        if x:hasmodule("ModuleEnginesRF") {
                            if x:getmodule("ModuleEnginesRF"):hasevent("shutdown engine") {
                                x:getmodule("ModuleEnginesRF"):doevent("shutdown engine").
                            }
                        }
                    }
                }
                if PadB sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,9.8,10,97.5,false").
                else sendMessage(Processor(volume("OrbitalLaunchMount")), "MechazillaArms,8.5,10,97.5,false").
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaPushers,0,0.25," + (0.7 * Scale) + ",false")).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaStabilizers," + maxstabengage)).
                sendMessage(Processor(volume("OrbitalLaunchMount")), ("MechazillaHeight," + 6*Scale + ",0.8")).
                OLM:getmodule("ModuleAnimateGeneric"):doevent("open clamps + qd").
                ClearInterfaceAndSteering().
                reboot.
            }
            if RSS {
                if round(ship:geoposition:lat, 3) = round(landingzone:lat, 3) and round(ship:geoposition:lng, 3) = round(landingzone:lng, 3) {}
                else {
                    set landingzone to latlng(round(ship:geoposition:lat, 6), round(ship:geoposition:lng, 6)).
                    set setting1:text to (landingzone:lat + "," + landingzone:lng).
                    SaveToSettings("Landing Coordinates", (landingzone:lat + "," + landingzone:lng)).
                }
            }
            else {
                if round(ship:geoposition:lat, 2) = round(landingzone:lat, 2) and round(ship:geoposition:lng, 2) = round(landingzone:lng, 2) {}
                else {
                    set landingzone to latlng(round(ship:geoposition:lat, 4), round(ship:geoposition:lng, 4)).
                    set setting1:text to (landingzone:lat + "," + landingzone:lng).
                    SaveToSettings("Landing Coordinates", (landingzone:lat + "," + landingzone:lng)).
                }
            }
            SaveToSettings("Launch Coordinates", (landingzone:lat + "," + landingzone:lng)).
            if kuniverse:activevessel = ship {
                ADDONS:TR:SETTARGET(landingzone).
            }
        }
        else if apoapsis < targetap {
            LogToFile("Launching").
        }.

        when altitude-LaunchElev > 243 then {
            lock throttle to LaunchThrottle().
        }
        when altitude-LaunchElev > 420 then {
            set LaunchRollVector to saveLRV.
        }
        lock steering to LaunchSteering().
        set steeringManager:rollpid:kd to 0.6.


        when cancelconfirmed and not ClosingIsRunning and LaunchButtonIsRunning then {
            Droppriority().
            AbortLaunch().
        }
        when apoapsis > BoosterAp - 3000*Scale and not AbortLaunchInProgress then {
            if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        }

        if Boosterconnected {
            set steeringManager:maxstoppingtime to 1.2*Scale.
            if BoosterSingleEngines set steeringManager:rollts to 4*Scale.
            when apoapsis > BoosterAp - 22000 * Scale^0.5 then {
                set steeringManager:pitchpid:kp to 0.3.
                set steeringManager:yawpid:kp to 0.3.
                set steeringManager:pitchpid:ki to 0.18.
                set steeringManager:yawpid:ki to 0.18.
                set steeringManager:rollpid:ki to 0.4/Scale.
                set steeringManager:rollpid:kd to 0.65.
                if BoosterSingleEngines set steeringManager:rolltorquefactor to 2.6*Scale. 
                else set steeringManager:rolltorquefactor to 8*Scale.  
                set SteeringManager:ROLLCONTROLANGLERANGE to 14.
                if kuniverse:timewarp:warp > 2 set kuniverse:timewarp:warp to 2.
                if ShipSubType:contains("Block2") or ShipType:contains("Block2") {
                    if kuniverse:timewarp:warp > 1 set kuniverse:timewarp:warp to 1.
                    set LaunchRollVector to up:vector.
                } 
                else if ShipType:contains("Block3") {
                    if kuniverse:timewarp:warp > 1 set kuniverse:timewarp:warp to 1.
                    set LaunchRollVector to -up:vector.
                }
                if HSRJet {
                    sendMessage(processor(volume("Booster")), "HSRJet").
                } 
                else {
                    sendMessage(processor(volume("Booster")), "NoHSRJet").
                } 
            }
            when apoapsis > BoosterAp - 7500 * Scale and ShipType = "Crew" then {
                HUDTEXT("Leave IVA ASAP! (to avoid stuck cameras)", 10, 2, 20, yellow, false).
            }
            when apoapsis > BoosterAp and not AbortLaunchInProgress then {
                if ShipSubType:contains("Block2") or ShipType:contains("Block2") set LaunchRollVector to up:vector.
                else if ShipType:contains("Block3") set LaunchRollVector to -up:vector.
                set config:ipu to 2000.
                set steeringManager:rolltorquefactor to 5.
                set Hotstaging to true.
                set MECOTime to time:seconds.
                LogToFile("MECO").
                set message1:text to "<b>MECO..</b>".
                set message2:text to "".
                set message3:text to "".
                sendMessage(processor(Volume("Booster")),"Hotstaging").
                    for fin in GridFins {
                        if fin:hasmodule("ModuleControlSurface") {
                            fin:getmodule("ModuleControlSurface"):SetField("deploy direction", false).
                            fin:getmodule("ModuleControlSurface"):SetField("authority limiter", 32).
                            fin:getmodule("ModuleControlSurface"):DoAction("deactivate roll control", true).
                        }
                        if fin:hasmodule("SyncModuleControlSurface") {
                            fin:getmodule("SyncModuleControlSurface"):SetField("deploy direction", false).
                            fin:getmodule("SyncModuleControlSurface"):SetField("authority limiter", 32).
                            fin:getmodule("SyncModuleControlSurface"):DoAction("deactivate roll control", true).
                        }
                    }
                //--------Group1
                if not BoosterType:contains("Block3") {
                    if BoosterSingleEngines {
                        set x to 1.
                        for eng in BoosterSingleEnginesRB {
                            if x = 4 or x = 8 or x = 12 or x = 16 or x = 20 eng:shutdown.
                            set x to x + 1.
                        }
                    }
                    wait until time:seconds > MECOTime + 0.24. //--------Group2
                    if BoosterSingleEngines {
                        set x to 1.
                        for eng in BoosterSingleEnginesRB {
                            if eng:hassuffix("activate") if x = 2 or x = 6 or x = 10 or x = 14 or x = 18 eng:shutdown.
                            set x to x + 1.
                        }
                    }
                    else BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).

                    if BoosterSingleEngines { //--------Group3
                        wait until time:seconds > MECOTime + 0.42. 
                        set x to 1.
                        for eng in BoosterSingleEnginesRB {
                            if eng:hassuffix("activate") if x = 3 or x = 7 or x = 11 or x = 15 or x = 19 eng:shutdown.
                            set x to x + 1.
                        }

                        wait until  time:seconds > MECOTime + 0.65. //--------Group4
                        set x to 1.
                        for eng in BoosterSingleEnginesRB {
                            if eng:hassuffix("activate") if x = 1 or x = 5 or x = 9 or x = 13 or x = 17 eng:shutdown.
                            set x to x + 1.
                        }
                        for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.

                        wait until  time:seconds > MECOTime + 0.85. //--------Group5
                        set x to 1.
                        for eng in BoosterSingleEnginesRC {
                            if x = 4 or x = 6 or x = 8 or x = 10 or x = 12 if eng:hassuffix("activate") eng:shutdown.
                            set x to x + 1.
                        }
                    }

                    wait until time:seconds > MECOTime + 1.1. //--------Group6
                    if not BoosterSingleEngines and ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 {
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                        wait 0.
                    }
                    if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                    else {
                        set x to 1.
                        for eng in BoosterSingleEnginesRC {
                            if x = 1 or x = 2 or x = 3 or x = 4 or x = 6 or x = 8 or x = 10 or x = 12 {} else if eng:hassuffix("activate") eng:shutdown.
                            set x to x + 1.
                        }
                    }
                }
                else {
                    if BoosterSingleEngines {
                        set x to 1.
                        for eng in BoosterSingleEnginesRC {
                            if x = 1 or x = 2 or x = 3 or x = 6 or x = 11 {} else if eng:hassuffix("activate") eng:shutdown.
                            set x to x + 1.
                        }
                        wait until time:seconds > MECOTime + 0.3. //--------Group2
                        set x to 1.
                        for eng in BoosterSingleEnginesRB {
                            if eng:hassuffix("activate") if x = 1 or x = 3 or x = 5 or x = 7 or x = 9 or x = 11 or x = 13 or x = 15 or x = 17 or x = 19 eng:shutdown.
                            set x to x + 1.
                        }
                        wait until  time:seconds > MECOTime + 0.7. //--------Group3
                        set x to 1.
                        for eng in BoosterSingleEnginesRB {
                            if eng:hassuffix("activate") if x = 2 or x = 4 or x = 6 or x = 8 or x = 10 or x = 12 or x = 14 or x = 16 or x = 18 or x = 20 eng:shutdown.
                            set x to x + 1.
                        }
                        for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
                    }
                    else {
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                        wait until  time:seconds > MECOTime + 0.8. //--------Group2
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                    }
                }
                //GridFins[0]:getmodule("ModuleControlSurface"):doaction("toggle deploy", true).
                //GridFins[2]:getmodule("ModuleControlSurface"):doaction("toggle deploy", true).
                set CargoBeforeSeparation to CargoMass.
                //if Tank:getmodule("ModuleB9PartSwitch"):getfield("current docking system") = "QD" {
                //    Tank:getmodule("ModuleB9PartSwitch"):DoAction("next docking system", true).
                //}
                set t to time:seconds.
                until time:seconds > t + 2 {
                    clearscreen.
                    SendPing().
                    BackGroundUpdate().
                    LaunchLabelData().
                    wait 0.05.
                }
                LogToFile("Starting stage-separation").
                set message1:text to "<b>Hot staging..</b>".
                set message2:text to "".
                set message3:text to "".
                set tgtspeed to ship:body:radius * sqrt(Planet1G / (ship:body:radius + TargetAp)).
                ShowHomePage().
                if defined HSR {
                    for x in range(0, HSR[0]:modules:length) {
                        if HSR[0]:getmodulebyindex(x):name = "ModuleEnginesFX" {
                            if HSR[0]:getmodulebyindex(x):hasevent("activate engine") {
                                HSR[0]:getmodulebyindex(x):DoEvent("activate engine").
                            }
                            break.
                        }
                    }
                }
                set steeringManager:maxstoppingtime to 0.4.
                until time:seconds > t + 2.42 {
                    clearscreen.
                    SendPing().
                    BackGroundUpdate().
                    LaunchLabelData().
                    wait 0.05.
                }
                lock throttle to 0.5.
                set IFT1SEI to false.
                updateTelemetry().
                unlock steering.
                if not cancelconfirmed {
                    sendMessage(Processor(volume("Booster")), "Boostback").
                }
                if defined HSR {
                    if ShipType:contains("Block3") and Vaccount = 3 {
                        if VACEngines[1]:hassuffix("Activate") VACEngines[1]:activate.
                        if VACEngines[2]:hassuffix("Activate") VACEngines[2]:activate.
                        if SLEngines[0]:hassuffix("Activate") {
                            SLEngines[0]:activate.
                            SLEngines[0]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                        }
                    }
                    else if ShipType:contains("Block3") and Vaccount = 6 {
                        if VACEngines[1]:hassuffix("Activate") VACEngines[1]:activate.
                        if VACEngines[2]:hassuffix("Activate") VACEngines[2]:activate.
                        if SLEngines[0]:hassuffix("Activate") {
                            SLEngines[0]:activate.
                            SLEngines[0]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                        }
                    }
                    else set quickengine3:pressed to true.
                }
                else set IFT1SEI to true.
                if IFT1SEI lock throttle to 0.
                updateTelemetry().
                if ShipType:contains("Block2") or ShipType:contains("Block3") {
                    if defined HSR {
                        HSR[0]:getmodule("ModuleDecouple"):doaction("Decouple", true).
                    }
                    wait 0.1.
                } 
                else if BoosterType:contains("Block3") {
                    print "Block 3".
                    if defined HSR {
                        HSR[0]:getmodule("ModuleDecouple"):doaction("Decouple", true).
                    }
                    Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
                    wait 0.1.
                    if Tank:getmodule("ModuleDockingNode"):hasaction("undock node") {
                        Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
                    }
                } 
                else if ShipType:contains("Block1") {
                    print "Block 1".
                    if defined HSR {
                        HSR[0]:getmodule("ModuleDockingNode"):doaction("undock node", true).
                        HSR[0]:getmodule("ModuleDecouple"):doaction("Decouple", true).
                    }
                    else {
                        BoosterCore[0]:getmodule("ModuleDockingNode"):doaction("undock node", true).
                        bFWDDome[0]:getmodule("ModuleDecouple"):DOACTION("Decouple", true).
                    }
                    Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
                    wait 0.1.
                    if Tank:getmodule("ModuleDockingNode"):hasaction("undock node") {
                        Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
                    }
                } 
                else {
                    if defined HSR {
                        HSR[0]:getmodule("ModuleDockingNode"):doaction("undock node", true).
                    }
                    else {
                        BoosterCore[0]:getmodule("ModuleDockingNode"):doaction("undock node", true).
                        bFWDDome[0]:getmodule("ModuleDecouple"):DOACTION("Decouple", true).
                    }
                    Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
                    wait 0.1.
                    if Tank:getmodule("ModuleDockingNode"):hasaction("undock node") {
                        Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
                    }
                }
                for eng in SLEngines {
                    eng:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
                    eng:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                }
                updateTelemetry().

                wait until SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE"):LENGTH = 0 and SHIP:PARTSNAMED("Block.3.AFT"):LENGTH = 0 and SHIP:PARTSNAMED("FNB.BL3.BOOSTERAFT"):LENGTH = 0.
                updateTelemetry().
                if not IFT1SEI set HotStageTime to time:seconds.
                else set HotStageTime to time:seconds + 2.
                set StageSepComplete to true.
                set ship:name to ("Starship " + ShipType).
                set Boosterconnected to false.
                set CargoAfterSeparation to CargoMass.
                InhibitButtons(1, 1, 1).
                set cancel:text to "<b>CANCEL</b>".
                rcs on.
                lock steering to LaunchSteering().
                set steeringManager:rolltorquefactor to 4.
                wait 0.1.
                set kuniverse:activevessel to vessel(ship:name).
                HideEngineToggles(1).
                //if Tank:getmodule("ModuleB9PartSwitch"):getfield("current docking system") = "BTB" {
                //    Tank:getmodule("ModuleB9PartSwitch"):DoAction("next docking system", true).
                //}
                set StageSepComplete to true.
                if RSS {
                    SetLoadDistances(ship, 1750000).
                }
                else if KSRSS {
                    SetLoadDistances(ship, 1150000).
                }
                else {
                    SetLoadDistances(ship, 950000).
                }
                LogToFile("Hot-Staging Complete").
                if IFT1SEI when time:seconds > HotStageTime - 1 then {
                    set quickengine3:pressed to true.
                    set HotStageTime to time:seconds + 0.2.
                }
                when time:seconds > HotStageTime + 0.16 then {
                    if BoosterType:contains("Block3") and Vaccount = 3 {
                        if SLEngines[1]:hassuffix("Activate") {
                            SLEngines[1]:activate.
                            SLEngines[1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                        } 
                        if SLEngines[2]:hassuffix("Activate") {
                            SLEngines[2]:activate.
                            SLEngines[2]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                        } 
                        if VACEngines[0]:hassuffix("Activate") VACEngines[0]:activate.
                    }
                    else if BoosterType:contains("Block3") and Vaccount = 6 {
                        if SLEngines[1]:hassuffix("Activate") {
                            SLEngines[1]:activate.
                            SLEngines[1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                        } 
                        if SLEngines[2]:hassuffix("Activate") {
                            SLEngines[2]:activate.
                            SLEngines[2]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                        } 
                        if VACEngines[0]:hassuffix("Activate") VACEngines[0]:activate.
                        if VACEngines[4]:hassuffix("Activate") VACEngines[4]:activate.
                        if VACEngines[5]:hassuffix("Activate") VACEngines[5]:activate.
                        if VACEngines[3]:hassuffix("Activate") VACEngines[3]:activate.
                    } 
                    set quickengine2:pressed to true.
                }
                when time:seconds > HotStageTime + 0.4 then {
                    set tgtThro to LaunchThrottle().
                    set curThro to throttle.
                    lock throttle to max(curThro, curThro + (tgtThro - curThro)*(time:seconds-HotStageTime-0.4)/2).
                    when throttle > tgtThro - 0.02 or time:seconds > HotStageTime + 1 then lock throttle to LaunchThrottle().
                }
                set config:ipu to CPUSPEED.
                list targets in shiplist.
                RenameShip().
            }
        }
        else {
            set StageSepComplete to true.
            rcs on.
            set quickengine2:pressed to true.
            set quickengine3:pressed to true.
            lock throttle to 1.
            set cancel:text to "<b>CANCEL</b>".
            set tgtspeed to ship:body:radius * sqrt(Planet1G / (ship:body:radius + TargetAp)).
            set Phase2Initilized to false.
            InhibitButtons(1, 1, 1).
        }

        when StageSepComplete then {
            set sAltitude:style:textcolor to white.
            set sSpeed:style:textcolor to white.
            set sLOXLabel:style:textcolor to white.
            set sLOXSlider:style:bg to "starship_img/telemetry_fuel".
            set sCH4Label:style:textcolor to white.
            set sCH4Slider:style:bg to "starship_img/telemetry_fuel".
            set sThrust:style:textcolor to white.
            steeringManager:RESETTODEFAULT().
            set steeringManager:pitchpid:ki to 0.3.
            set steeringManager:pitchpid:kd to 0.5.
            set steeringManager:yawpid:ki to 0.3.
            set steeringManager:yawpid:kd to 0.5.
            set config:ipu to CPUSPEED.
            when time:seconds > HotStageTime + 1.5 then {
                set Booster to Vessel("Booster").
                for eng in SLEngines {
                    eng:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
                }
                set HotstageSwitch to true.
            }
            when time:seconds > HotStageTime + 2 then {
                KUniverse:forceactive(vessel("Booster")).
            }
            when time:seconds > HotStageTime + 3 then {
                lock steering to LaunchSteering().
            }
            when time:seconds > HotStageTime + 4 then {
                set HotstageSwitch to false.
            }

            when altitude > 0.72*TargetAp then {
                set LaunchRollVector to heading(mod(myAzimuth - 270, 360),0):vector.
                if vang(north:vector, LaunchRollVector) > 270 {
                    set LaunchRollVector to -LaunchRollVector.
                }
            }

            when deltav < 89 and deltav > 0 or throttle < 0.42 and deltav < 600*Scale and deltav > 0 then {
                set quickengine3:pressed to false.
            }

            if ShipType = "Depot" {
                set steeringmanager:yawtorquefactor to 0.1.
            }
            if STOCK {
                set steeringmanager:pitchtorquefactor to 0.5.
            }
        }

        when apoapsis > TargetAp*0.9 and periapsis > -TargetAp then {
            set InsertionPlanned to true.
            SaveToSettings("InsertionPlanned", "true").
        }

        until BurnComplete or AbortLaunchInProgress {
            clearscreen.
            SendPing().
            BackGroundUpdate().
            LaunchLabelData().
            //print "OPCodes left    until: " + opcodesleft.
            wait 0.1.
        }
        
        if not fullAuto g:show().

        //set MJasc:ENABLED to false.
        if SBTO unlock steering. 
        else lock steering to prograde.
        SteeringManager:RESETTODEFAULT().
        set steeringmanager:pitchtorquefactor to 0.75.
        set steeringmanager:yawtorquefactor to 0.75.
        set steeringmanager:rolltorquefactor to 0.75.
        wait 0.001.
        lock throttle to 0.
        if NrOfVacEngines = 3 {
            SLEngines[0]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
            SLEngines[1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
            SLEngines[2]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
            if SLEngines[0]:getmodule("ModuleSEPRaptor"):GetField("actuate out") = true
                SLEngines[0]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", false).
            if SLEngines[1]:getmodule("ModuleSEPRaptor"):GetField("actuate out") = true
                SLEngines[1]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", false).
            if SLEngines[2]:getmodule("ModuleSEPRaptor"):GetField("actuate out") = true
                SLEngines[2]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", false).
        }
        wait 0.001.
        if hasnode {
            remove nextnode.
            wait 0.001.
        }
        ShutDownAllEngines().
        BackGroundUpdate().
        if not SBTO { InsertionBurn().
        until InsertBurnComplete {
            clearScreen.
            SendPing().
            LaunchLabelData().
            wait 0.1.
        }}
        set InsertionPlanned to false.
        SaveToSettings("InsertionPlanned", "false").
        if Booster:connection:isconnected sendMessage(Booster,"SECO").
        set DistanceToTarget to ((landingzone:lng - ship:geoposition:lng) * Planet1Degree).
        LogToFile("Distance flown from Launch Site to Orbit Complete: " + round(DistanceToTarget, 3) + "km").
        if not (LiftOffTime = 0) {
            LogToFile("Circularization Burn Finished. Time since Lift-Off: " + timeSpanCalculator(time:seconds - LiftOffTime)).
        }
        sas on.
        set message1:text to "<b>Current Orbit:</b>  " + round(APOAPSIS / 1000, 1) + "km x " + round(PERIAPSIS / 1000, 1) + "km".
        set message2:text to "<b>Orbit achieved!</b>".
        set message3:text to "<b>Launch Program completed..</b>".
        wait 0.001.
        HideEngineToggles(1).
        wait 0.001.
        Droppriority().
        rcs off.
        HUDTEXT("Ship: Orbit achieved! Interface shutdown commanded..", 10, 2, 22, green, false).
        wait 0.001.
        set ship:name to ("Starship " + ShipType + " Orbit").
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        ShowHomePage().
        LogToFile("Launch Complete").
        wait 3.
        if not RSS HUDTEXT("Booster: Automated Return is in progress..", 15, 2, 22, white, false).
        LogToFile("Launch Program Ended").
        print "Launch Program Ended".
        SetLoadDistances(ship, "default").
        ClearInterfaceAndSteering().
    }
}.

function LaunchThrottle {
    local thr is 0.
    SendPing().
    if Boosterconnected {
        set gLoad to ship:maxThrust / (ship:mass * 9.805).
        if ship:q > 0.25 {
            set thr to 1 - 0.0033 * 32/max(1,CargoMass/1000) - 4.2 * (ship:q - 0.25).
        }
        else if gLoad > 2.2 {
            set thr to 1 - 0.0033 * 32/max(1,CargoMass/1000) - 0.12 * (gLoad - 2.2).
        }
        else {
            set thr to 1 - 0.0033 * 32/max(1,CargoMass/1000).
        }
        if apoapsis > BoosterAp {
            set thr to max((1 - 0.0033 * 32/max(1,CargoMass/1000) - 0.12 * (gLoad - 2.2))/2 
                        + min((1 - 0.0033 * 32/max(1,CargoMass/1000) - 0.12 * (gLoad - 2.2))/2 
                        - ((apoapsis - BoosterAp) / BoosterThrottleDownAlt),0.5),0.5).
        }
    }
    else {
        set ApoapsisVelocity to sqrt(ship:body:mu * ((2 / (ship:body:radius + APOAPSIS)) - (1 / ship:obt:semimajoraxis))).
        if MaintainVS {
            set OrbitalVelocity to ship:body:radius * sqrt(9.81 / (ship:body:radius + altitude)).
            set deltaV to OrbitalVelocity - velocity:orbit:mag.
        }
        else {
            set OrbitalVelocity to ship:body:radius * sqrt(9.81 / (ship:body:radius + targetap)).
            set deltaV to OrbitalVelocity - ApoapsisVelocity.
        }
        set TimeToOrbitCompletion to TimeFromLaunchToOrbit - (time:seconds - LiftOffTime).
        set DesiredAccel to max(deltaV / max(1,TimeToOrbitCompletion), 0.42 * MaxAccel).
        if MaxAccel < 10 set MaxAccel to 10.
        if quickengine2:pressed {
            if defined CargoBeforeSeparation and defined CargoAfterSeparation {
                set MaxAccel to max((ship:availablethrust / (ship:mass + ((CargoBeforeSeparation - CargoAfterSeparation) / 1000))), 0.000001).
            }
            else {
                set MaxAccel to max(ship:availablethrust / (ship:mass), 0.000001).
            }
            if (periapsis < 0 and SBTO) or (periapsis < -3000*Scale and not SBTO) {
                if apoapsis < targetap + 7500*Scale {
                    if apoapsis < targetap or MaintainVS and verticalspeed < 0 {
                        set thr to max(min((Scale * Planet1G) / MaxAccel, max(deltaV / MaxAccel, 0.1)), 0.33).
                    }
                    else {
                        set thr to max(min(DesiredAccel / MaxAccel, max(deltaV / MaxAccel, 0.1)), 0.33).
                    }
                }
                else if periapsis < (ship:body:atm:height + TargetAp) / 2 {
                    set thr to max(min(DesiredAccel / MaxAccel, max(deltaV / MaxAccel, 0.1)), 0.33).
                }
                else {
                    set thr to 0.
                    if periapsis > body:atm:height {
                        set BurnComplete to true.
                    }
                }
            }
            else if periapsis < TargetAp - OrbitPrecision and periapsis < altitude - OrbitPrecision and SBTO {
                set thr to 0.33.
            }
            else {
                set thr to 0.
                if (periapsis > body:atm:height and SBTO) or (periapsis > -3000*Scale and not SBTO) {
                    set BurnComplete to true.
                }
                else {
                    set SBTO to false.
                    set BurnComplete to true.
                }
            }
        }
    }
    return min(max(thr,0),1).
}

Function LaunchSteering {
    //set drawTgtRoll to vecDraw(Tank:position, steeringManager:target:topvector, green, "Roll", 30, true, 0.016).
    //set drawRoll to vecDraw(Tank:position, facing:topvector, red, "Roll", 15, true, 0.01).
    set myAzimuth to LAZcalc(LaunchData).
    clearscreen.
    print "Steering Error: " + round(SteeringManager:angleerror, 2).
    print "Roll Error: " + round(steeringManager:rollerror, 2).
    print " ".
    print runningEngines.
    //set unusedLines to opcodesleft.
    //print "CPU operations: " + (config:ipu-unusedLines):tostring +"/"+config:ipu + " (unused: "+opcodesleft+")".
    //print "CPU speed: " + config:ipu.
    //print " ".

    if hastarget {
        set TargetError to vang(normal(target:orbit), normal(ship:orbit)).
        if vdot(ship:velocity:orbit, normal(target:orbit)) < 0 {
            set TargetError to -TargetError.
        }
        print "Target Error: " + round(TargetError, 2).
    }
    else if not (TargetShip = 0) {
        set target to TargetShip.
    }

    if Boosterconnected and RadarAlt > 42 and not WaitTime and not Hotstaging and BoosterSingleEngines and not TFinstalled {
        set WaitTime to true.
        if random() < ifIgnCha {
            set failedEngNr to min(max(floor(random()*33),0),32).
            print failedEngNr.
            if failedEngNr > 12 if BoosterSingleEnginesRB[failedEngNr-13]:hassuffix("activate") BoosterSingleEnginesRB[failedEngNr-13]:shutdown.
            else if BoosterSingleEnginesRC[failedEngNr]:hassuffix("activate") BoosterSingleEnginesRC[failedEngNr]:shutdown.
        }
        local failureTimer to time:seconds.
        when time:seconds - failureTimer > 4 then {
            set WaitTime to false.
        }
    }

    if alt:radar < 80*Scale {
        if vAng(-facing:topvector,vCrs(up:vector,north:vector)) < 91 {
            set result to lookdirup(heading(vAng(-facing:topvector,north:vector), 90):vector, LaunchRollVector).
        }
        else {
            set result to lookdirup(heading(180+vAng(-facing:topvector,north:vector), 90):vector, LaunchRollVector).
        }
    } 
    else if altitude - LaunchElev < 120*Scale {
        if vAng(-facing:topvector,vCrs(up:vector,north:vector)) < 91 {
            set result to lookdirup(heading(vAng(-facing:topvector,north:vector), 88):vector, LaunchRollVector).
        }
        else {
            set result to lookdirup(heading(180+vAng(-facing:topvector,north:vector), 88):vector, LaunchRollVector).
        }
    } 
    else if altitude - LaunchElev < 1000 {
        if RSS {
            set targetpitch to 89 - (7.3 * SQRT(max((altitude - 120 - LaunchElev), 0)/1600)).
        }
        else if KSRSS {
            if RESCALE {
                set targetpitch to 89 - (8.375 * SQRT(max((altitude - 120 - LaunchElev), 0)/1700)).
            }
            else {
                set targetpitch to 89 - (9.625 * SQRT(max((altitude - 120 - LaunchElev), 0)/1700)).
            }
        }
        else {
            set targetpitch to 89 - (10 * SQRT(max((altitude - 120 - LaunchElev), 0)/1650)).
        }
        set result to lookdirup(heading(myAzimuth + 3 * TargetError, targetpitch):vector, LaunchRollVector).
    } 
    else if apoapsis > BoosterAp - 22000 * Scale and Boosterconnected and not Hotstaging {
        if apoapsis > BoosterAp - 10000 * Scale and Boosterconnected {
            //set steeringManager:pitchtorquefactor to 0.14*Scale.
            //set steeringManager:yawtorquefactor to 0.14*Scale.
            if kuniverse:timewarp:warp > 1 set kuniverse:timewarp:warp to 1.
            set ins_ref_ap to apoapsis.
            
            set deltaAp to TargetAp - apoapsis.
            set etaApNow to eta:apoapsis.
            set hSpeed to max(groundspeed,1).
            set neededVspeed to deltaAp / max(etaApNow,1).
            set ins_ref_fpa to arctan(neededVspeed/hSpeed).
            set Phase1Min to ins_ref_fpa * 0.08 + CargoMass/MaxCargoToOrbit.

            when apoapsis > TargetAp then set Phase1Min to -8.
            set ins_phase2_fpa to -1.
            set Phase2Initilized to false.
            when Phase2 then {
                set ins_phase2_fpa to InsertionPitch.
                set Phase2Initilized to true.
            }
            set Hotstaging to true.
        }
        else {
            if RSS {
                set result to lookDirUp(srfPrograde:vector + 0.18*up:vector, LaunchRollVector).
            } else {
                set result to lookDirUp(srfPrograde:vector + 0.2*up:vector, LaunchRollVector).
            }
        }
    }
    else if Boosterconnected and not Hotstaging and not BoosterType:contains("Block3") {
        if RSS {
            if ShipType = "Depot" {
                set targetpitch to 90 - (8.2 * SQRT(max((altitude - 250 - LaunchElev), 0)/1100)).
            }
            else {
                set targetpitch to 90 - (8.5 * SQRT(max((altitude - 250 - LaunchElev), 0)/1100))*min(1, (30000/max(30000,CargoMass))^0.6).
            }
        }
        else if KSRSS {
            if RESCALE {
                if ShipType = "Depot" {
                    set targetpitch to 90 - (8.1 * SQRT(max((altitude - 250 - LaunchElev), 0)/1250)).
                }
                else {
                    set targetpitch to 90 - (8.25 * SQRT(max((altitude - 250 - LaunchElev), 0)/1150))*min(1, (30000/max(30000,CargoMass))^0.6).
                }
            }
            else {
                if ShipType = "Depot" {
                    set targetpitch to 90 - (8.15 * SQRT(max((altitude - 250 - LaunchElev), 0)/1200)).
                }
                else {
                    set targetpitch to 90 - (8.4 * SQRT(max((altitude - 250 - LaunchElev), 0)/1100))*min(1, (40000/max(40000,CargoMass))^0.6).
                }
            }
        }
        else {
            if ShipType = "Depot" {
                set targetpitch to 90 - (6.5 * SQRT(max((altitude - 250 - LaunchElev), 0)/1050)).
            }
            else {
                set targetpitch to 90 - (11 * SQRT(max((altitude - 250 - LaunchElev), 0)/1000))*min(1, (30000/max(30000,CargoMass))^0.6).
            }
        }
        set result to lookdirup(heading(myAzimuth + 3 * TargetError, targetpitch):vector, LaunchRollVector).
    }
    else if Boosterconnected and not Hotstaging {
        if RSS {
            if ShipType = "Depot" {
                set targetpitch to 90 - (8.2 * SQRT(max((altitude - 250 - LaunchElev), 0)/1100)).
            }
            else {
                set targetpitch to 90 - (8.6 * SQRT(max((altitude - 250 - LaunchElev), 0)/1050))*min(1, (30000/max(30000,CargoMass))^0.6).
            }
        }
        else if KSRSS {
            if RESCALE {
                if ShipType = "Depot" {
                    set targetpitch to 90 - (8.1 * SQRT(max((altitude - 250 - LaunchElev), 0)/1150)).
                }
                else {
                    set targetpitch to 90 - (8.35 * SQRT(max((altitude - 250 - LaunchElev), 0)/1000))*min(1, (30000/max(30000,CargoMass))^0.6).
                }
            }
            else {
                if ShipType = "Depot" {
                    set targetpitch to 90 - (9.25 * SQRT(max((altitude - 250 - LaunchElev), 0)/1100)).
                }
                else {
                    set targetpitch to 90 - (9.4 * SQRT(max((altitude - 250 - LaunchElev), 0)/1050))*min(1, (30000/max(30000,CargoMass))^0.6).
                }
            }
        }
        else {
            if ShipType = "Depot" {
                set targetpitch to 90 - (6.5 * SQRT(max((altitude - 250 - LaunchElev), 0)/1050)).
            }
            else {
                set targetpitch to 90 - (11 * SQRT(max((altitude - 250 - LaunchElev), 0)/950))*min(1, (30000/max(30000,CargoMass))^0.6).
            }
        }
        set result to lookdirup(heading(myAzimuth + 3 * TargetError, targetpitch):vector, LaunchRollVector).
    }
    else {
        set ProgradeAngle to 90 - vAng(up:vector,prograde:forevector).
        set currentPitch to 90 - vAng(up:vector, facing:forevector).

        if alt:radar < TargetAp * (0.915 + 0.05*Scale) and not Phase2 {
            set progressAp to max(0, min((apoapsis - ins_ref_ap) / max(TargetAp - ins_ref_ap,1), 1)).
            set InsertionPitch to max(Phase1Min, ins_ref_fpa * (1-progressAp)^(0.5625*Scale)).
            set InsertionPitch to min(InsertionPitch,45).
            set fpaError to ProgradeAngle - InsertionPitch.
            set progressInsertion to velocity:orbit:mag/tgtspeed.
            set FinalGravFF to -99.
            set FinalvSpeedCorrection to -99.
            set Phase2 to false.
        }
        else {
            set Phase2 to true.
            set gravF to (Planet1G - (min(tgtspeed-1,vxcl(up:vector,velocity:orbit):mag + DesiredAccel)^2 / (ship:body:radius + ship:altitude))) * ship:mass.
            set gravFF to  min(10,max(0, arcsin(max(-1, min(gravF / max(ship:availablethrust * throttle,1) ,1))) )) * (Scale - 0.64).
            set vSpeedCorrection to vSpeedPID:update(time:seconds, verticalspeed^3).

            set FinalGravFF to gravFF * max(0,min(1, ( 4 /max(0.01, verticalSpeed+4)  )^0.6)).
            set FinalvSpeedCorrection to vSpeedCorrection * min(1,(1-progressInsertion)/0.004).
            set InsertionPitch to max(-9/(Scale^2), min(FinalGravFF + FinalvSpeedCorrection,  8)).

            set fpaError to ProgradeAngle*2.
            set progressInsertion to velocity:orbit:mag/tgtspeed.
        }


        if not Boosterconnected {
            set insPIDoutput to insPID:update(time:seconds, fpaError).
        }
        else {
            set insPIDoutput to 0.
        }


        print " ".
        print "Target Pitch: " + round(InsertionPitch + insPIDoutput, 1) + "°".
        print "Current Pitch: " + round(currentPitch, 1) + "°".
        print "Prograde: " + round(ProgradeAngle,1)  + "°  " + "Target: " + round(InsertionPitch,1)  + "° (" + round(FinalGravFF,1) + " | " + round(FinalvSpeedCorrection,1) + ")".
        if Phase2 print "CounterGAngle: " + round(gravFF,1) + "°".
        print "Correction: " + round(insPIDoutput,1)  + "°".
        print "ApProgress: " + round(progressAp*100) + "%".
        print "Phase2: " + Phase2 + " Ini: " + Phase2Initilized.
        print "InsertionProgress: " + round(progressInsertion*100) + "%".
        print "vSpeed: " + round(verticalSpeed,1) + " m/s".
        print "Ap: " + round(apoapsis/1000,3). 
        print "Alt: " + round(alt:radar/1000,3).
        print "Pe: " + round(periapsis/1000,3).
        print "Desired Accel: " + round(DesiredAccel / 9.805, 2) + "G".
        print "Ratio: " + round(DesiredAccel / MaxAccel, 2).
        print "Time to Orbit Completion: " + round(TimeToOrbitCompletion) + "s".
        print " ".

        set result to lookdirup(heading(myAzimuth + 3 * TargetError, (InsertionPitch + insPIDoutput)):vector, LaunchRollVector).
        if not Boosterconnected rcs on.
    }
    return result.
}


function LaunchLabelData {
    if not (LaunchLabelIsRunning) {
        set LaunchLabelIsRunning to true.
        set SteeringError to steeringmanager:angleerror.
        if kuniverse:timewarp:warp > 1 and altitude - LaunchElev > 500 and altitude - LaunchElev < 2500 {
            set kuniverse:timewarp:warp to 1.
        }
        if altitude - LaunchElev > 2000 and altitude - LaunchElev < 3000 and kuniverse:timewarp:warp = 1 {
            set kuniverse:timewarp:warp to 4.
        }
        else if apoapsis > BoosterAp - 8000*Scale {
            if not StageSepComplete {
                if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
            }
        }
        set DownRange to landingzone:distance / 1000.
        if altitude - LaunchElev < 500 {
            if not ClosingIsRunning {
                set message1:text to "<b>Actual/Target Apoapsis:</b>   " + round(apoapsis/1000,1) + "/" + round(targetap / 1000, 1) + "km".
                set message2:text to "<b>Guidance (Az./Pitch):</b>         " + round(myAzimuth + TargetError, 1) + "°/90°".
                set message3:text to "<b>Down Range:</b>                         " + round(DownRange, 1) + "km".
            }
        }
        else {
            if not ClosingIsRunning {
                set message1:text to "<b>Actual/Target Apoapsis:</b>   " + round(apoapsis/1000,1) + "/" + round(targetap / 1000, 1) + "km".
            }
            else {
                if defined Booster and not ClosingIsRunning {
                    if not Booster:isdead {
                        if Booster:status = "LANDED" {
                            set message3:text to "<b>Booster Landing Confirmed!</b>".
                        }
                        else {
                            set message3:text to "".
                            //set message3:text to "<b>Booster Alt / Spd:</b> " + round((Booster:altitude - landingzone:terrainheight) / 1000, 1) + "km / " + round(Booster:airspeed) + "m/s".
                        }
                    }
                    else {
                        set message3:text to "<b>Booster Loss of Signal..</b>".
                        set message3:style:textcolor to yellow.
                    }
                }
            }
            if Boosterconnected {
                if not ClosingIsRunning {
                    if abs(SteeringError) < 2.5 {
                        set message2:text to "<b>Guidance (Az./Pitch/Err):</b>  " + round(myAzimuth + TargetError, 1) + "°/" + round(targetpitch, 1) + "°/" + round(SteeringError, 1) + "°".
                    }
                    else if abs(SteeringError) < 35 {
                        set message2:text to "<b>Guidance (Az./Pitch/Err):</b>  " + round(myAzimuth + TargetError, 1) + "°/" + round(targetpitch, 1) + "°/<color=yellow>" + round(SteeringError, 1) + "°</color>".
                    }
                    else {
                        set message2:text to "<b>Guidance (Az./Pitch/Err):</b>  " + round(myAzimuth + TargetError, 1) + "°/" + round(targetpitch, 1) + "°/<color=red>" + round(SteeringError, 1) + "°</color>".
                    }
                    set message3:text to "<b>Down Range:</b>                         " + round(DownRange, 1) + "km".
                }
            }
            else {
                if not ClosingIsRunning {
                    if abs(SteeringError) < 2.5 {
                        set message2:text to "<b>Guidance (Az./Pitch/Err):</b>  " + round(myAzimuth + TargetError, 1) + "°/" + round(ProgradeAngle + OrbitBurnPitchCorrection, 1) + "°/" + round(SteeringError, 1) + "°".
                    }
                    else if abs(SteeringError) < 35 {
                        set message2:text to "<b>Guidance (Az./Pitch/Err):</b>  " + round(myAzimuth + TargetError, 1) + "°/" + round(ProgradeAngle + OrbitBurnPitchCorrection, 1) + "°/<color=yellow>" + round(SteeringError, 1) + "°</color>".
                    }
                    else {
                        set message2:text to "<b>Guidance (Az./Pitch/Err):</b>  " + round(myAzimuth + TargetError, 1) + "°/" + round(ProgradeAngle + OrbitBurnPitchCorrection, 1) + "°/<color=red>" + round(SteeringError, 1) + "°</color>".
                    }
                    if defined Booster and time:seconds > HotStageTime + 4 {
                        if not Booster:isdead {
                            if Booster:status = "LANDED" {
                                set message3:text to "<b>Booster Landing Confirmed!</b>".
                            }
                            else {
                                set message3:text to "".
                                //set message3:text to "<b>Booster Alt / Spd:</b>                " + round((Booster:altitude - landingzone:terrainheight) / 1000, 1) + "km / " + round(Booster:airspeed) + "m/s".
                            }
                        }
                        else {
                            set message3:text to "<b>Booster Loss of Signal..</b>".
                            set message3:style:textcolor to yellow.
                        }
                    }
                }
            }
        }
        if not (BurnComplete) {
            LogToFile("Launch Telemetry").
            if ship:name:contains("OrbitalLaunchMount") {
                set ship:name to ("Starship " + ShipType).
            }
            BackGroundUpdate().
        }
        set LaunchLabelIsRunning to false.
    }
}


FUNCTION LAZcalc_init {
    PARAMETER
        desiredAlt, //Altitude of desired target orbit (in *meters*)
        desiredInc. //Inclination of desired target orbit

    PARAMETER autoNodeEpsilon IS 10. // How many m/s north or south
        // will be needed to cause a north/south switch. Pass zero to disable
        // the feature.
    SET autoNodeEpsilon to ABS(autoNodeEpsilon).

    //We'll pull the latitude now so we aren't sampling it multiple times
    if not (ship:status = "FLYING") and not (ship:status = "SUB_ORBITAL") {
        set launchLatitude to SHIP:LATITUDE.
    }
    else {
        set launchLatitude to -0.0972.
    }

    LOCAL data IS LIST().   // A list is used to store information used by LAZcalc

    //Orbital altitude can't be less than sea level
    IF desiredAlt <= 0 {
        PRINT "Target altitude cannot be below sea level".
        SET launchAzimuth TO 1/0.		//Throws error
    }.

    //Determines whether we're trying to launch from the ascending or descending node
    LOCAL launchNode TO "Ascending".
    IF desiredInc < 0 {
        SET launchNode TO "Descending".

        //We'll make it positive for now and convert to southerly heading later
        SET desiredInc TO ABS(desiredInc).
    }.

    //Orbital inclination can't be less than launch latitude or greater than 180 - launch latitude
    IF ABS(launchLatitude) > desiredInc {
        SET desiredInc TO ABS(launchLatitude).
        //HUDTEXT("Inclination impossible from current latitude, setting inclination to: " + round(desiredInc, 2) + "°", 10, 2, 20, RED, FALSE).
        SaveToSettings("Launch Inclination", round(desiredInc, 2)).
        set setting3:text to (round(desiredInc, 2) + "°").
    }.

    IF 180 - ABS(launchLatitude) < desiredInc {
        SET desiredInc TO 180 - ABS(launchLatitude).
        //HUDTEXT("Inclination impossible from current latitude, setting inclination to: " + round(desiredInc, 2) + "°", 10, 2, 20, RED, FALSE).
        SaveToSettings("Launch Inclination", round(desiredInc, 2)).
        set setting3:text to (round(desiredInc, 2) + "°").
    }.

    //Does all the one time calculations and stores them in a list to help reduce the overhead or continuously updating
    LOCAL equatorialVel IS (2 * CONSTANT():Pi * BODY:RADIUS) / BODY:ROTATIONPERIOD.
    LOCAL targetOrbVel IS SQRT(BODY:MU/ (BODY:RADIUS + desiredAlt)).
    data:ADD(desiredInc).       //[0]
    data:ADD(launchLatitude).   //[1]
    data:ADD(equatorialVel).    //[2]
    data:ADD(targetOrbVel).     //[3]
    data:ADD(launchNode).       //[4]
    data:ADD(autoNodeEpsilon).  //[5]
    RETURN data.
}.

FUNCTION LAZcalc {
    PARAMETER
        data. //pointer to the list created by LAZcalc_init
    LOCAL inertialAzimuth IS ARCSIN(MAX(MIN(COS(data[0]) / COS(SHIP:LATITUDE), 1), -1)).
    LOCAL VXRot IS data[3] * SIN(inertialAzimuth) - data[2] * COS(data[1]).
    LOCAL VYRot IS data[3] * COS(inertialAzimuth).

    // This clamps the result to values between 0 and 360.
    LOCAL Azimuth IS MOD(ARCTAN2(VXRot, VYRot) + 360, 360).

    IF data[5] {
        LOCAL NorthComponent IS VDOT(SHIP:VELOCITY:ORBIT, SHIP:NORTH:VECTOR).
        IF NorthComponent > data[5] {
            SET data[4] TO "Ascending".
        }
        ELSE IF NorthComponent < -data[5] {
            SET data[4] to "Descending".
        }.
    }.

    //Returns northerly azimuth if launching from the ascending node
    IF data[4] = "Ascending" {
        RETURN Azimuth.

    //Returns southerly azimuth if launching from the descending node
    }
    ELSE IF data[4] = "Descending" {
        IF Azimuth <= 90 {
            RETURN 180 - Azimuth.

        }
        ELSE IF Azimuth >= 270 {
            RETURN 540 - Azimuth.

        }.
    }.
}.

function InsertionDVAt {
    parameter tInsert. 
    local rVec is positionat(ship, tInsert) - ship:body:position.
    local vVec is velocityat(ship, tInsert):orbit.
    return sqrt(ship:body:mu / rVec:mag) * vxcl(rVec, vVec):normalized - vVec.
}

function InsertionDV {
    local rVec is -ship:body:position.
    local vVec is ship:velocity:orbit.
    return sqrt(ship:body:mu / rVec:mag) * vxcl(rVec, vVec):normalized - vVec.
}

function InsertionBurn {
    parameter AlignTime is 20.
    sas off.
    set textbox:style:bg to "starship_img/starship_main_square_bg".

    set InsertBurnComplete to false.
    set config:ipu to CPUSPEED.
    local mST is steeringManager:maxstoppingtime.
    set steeringManager:maxstoppingtime to mST/2.

    if periapsis > body:atm:height and apoapsis - periapsis < OrbitPrecision {
        LogToFile("Insertion Burn skipped, orbit already within precision").
        set InsertBurnComplete to true.
        return.
    }

    lock InsMaxAccel to max(SLEngines[InsertEngNr]:possiblethrust, 0.001) / ship:mass.
    lock InsBurnAccel to min(19.62, InsMaxAccel).

    if eta:apoapsis > 0.5 * ship:orbit:period set tNode to time:seconds + AlignTime.
    else set tNode to time:seconds + eta:apoapsis.
    set InsBurnDur to InsertionDVAt(tNode):mag / InsBurnAccel.
    if tNode - 0.5 * InsBurnDur < time:seconds + AlignTime {
        set tNode to time:seconds + AlignTime + 0.5 * InsBurnDur.
    }

    lock InsDVVec to InsertionDV().
    lock InsDeltaV to InsDVVec:mag.
    lock InsBurnDuration to InsDeltaV / InsBurnAccel.
    LogToFile("Insertion Burn planned: dV " + round(InsDeltaV, 1) + "m/s, Engine " + InsertEngNr).

    set runningprogram to "Insertion Burn".
    set EngineFail to false.
    set InsAttempts to 0.
    set InsDone to false.
    rcs on.

    until InsDone or InsAttempts > 2 or AbortLaunchInProgress {
        set InsAttempts to InsAttempts + 1.
        set EngineFail to false.

        set InsOffsetAngle to vang(ship:position - SLEngines[InsertEngNr]:position, facing:forevector).
        lock InsBVec to InsDVVec * AngleAxis(InsOffsetAngle, up:vector).
        if SLEngines[InsertEngNr]:hassuffix("activate") SLEngines[InsertEngNr]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
        if SLEngines[InsertEngNr]:hassuffix("activate") SLEngines[InsertEngNr]:getmodule("ModuleSEPRaptor"):setfield("actuate limit", 100 * InsOffsetAngle / slActuateTravel(SLEngines[InsertEngNr]:getmodule("ModuleSEPRaptor"))).
        if InsertEngNr = 0 set InsRoll to 0.
        else if InsertEngNr = 1 set InsRoll to -120.
        else if InsertEngNr = 2 set InsRoll to 120.

        lock steering to lookdirup(InsBVec, AngleAxis(InsRoll, InsBVec) * vcrs(up:vector, InsBVec):normalized).

        set InsOthersOut to false.
        set bTime to tNode - 0.5 * InsBurnDuration.
        until time:seconds > bTime or AbortLaunchInProgress {
            set bTime to tNode - 0.5 * InsBurnDuration.
            if not InsOthersOut and time:seconds > bTime - 1.6 {
                for i in range(0, SLEngines:length) {
                    if not (i = InsertEngNr) and SLEngines[i]:hassuffix("activate")
                        SLEngines[i]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
                }
                set InsOthersOut to true.
            }
            if kuniverse:timewarp:warp > 0 set kuniverse:timewarp:warp to 0.
            set message1:text to "<b>Insertion Burn in:</b>  " + timeSpanCalculator(max(0, bTime - time:seconds)).
            set message2:text to "<b>ΔV:</b>  <color=yellow>" + round(InsDeltaV, 1) + "m/s</color>   <b>Engine:</b> <color=magenta>SL " + (InsertEngNr+1) + "</color>".
            set message3:text to "<b>Burn Duration:</b>      " + round(InsBurnDuration) + "s   <b>Err:</b> " + round(vang(InsBVec, facing:forevector), 1) + "°".
            BackGroundUpdate().
            wait 0.05.
        }
        if AbortLaunchInProgress break.

        set tAlign to time:seconds + 10.
        until vang(InsBVec, facing:forevector) < 5 or time:seconds > tAlign {
            BackGroundUpdate().
            wait 0.05.
        }

        LogToFile("Starting Insertion Burn (Engine " + InsertEngNr + ", Attempt " + InsAttempts + ")").
        set runningprogram to "Performing Insertion".
        if SLEngines[InsertEngNr]:hassuffix("activate") SLEngines[InsertEngNr]:activate.
        set tIgn to time:seconds.
        set tBurnMax to time:seconds + 3 * InsBurnDuration + 15.

        until vdot(facing:forevector, InsDVVec) < 0 or InsDeltaV < 0.2 or time:seconds > tBurnMax or AbortLaunchInProgress {
            BackGroundUpdate().
            if vang(facing:forevector, InsBVec) < 10 or InsDeltaV < 2.4 {
                lock throttle to max(min(InsDeltaV / InsMaxAccel, InsBurnAccel / InsMaxAccel), 0.2).
            }
            else lock throttle to 0.
            if shipThrust < 20 and throttle > 0.1 and time:seconds > tIgn + 1.5 {
                set EngineFail to true.
                break.
            }
            if InsDeltaV > 5 lock steering to lookdirup(InsBVec, ship:facing:topvector).
            else lock steering to "kill".
            if kuniverse:timewarp:warp > 0 set kuniverse:timewarp:warp to 0.
            set message1:text to "<b>Performing Insertion Burn..</b>".
            set message2:text to "<b>ΔV left:</b>  <color=yellow>" + round(InsDeltaV, 1) + "m/s</color>   <b>Orbit:</b> " + round(apoapsis/1000, 1) + "km x " + round(periapsis/1000, 1) + "km".
            set message3:text to "<b>Burn Duration:</b>      " + round(InsBurnDuration) + "s".
            wait 0.05.
        }
        set waitIns to true.
        if InsDeltaV < 0.4 {
            lock throttle to 0.
            if SLEngines[InsertEngNr]:hassuffix("activate") SLEngines[InsertEngNr]:shutdown.
            set waitIns to false.
        }
        else when InsDeltaV < 0.5 then {
            lock throttle to 0.
            if SLEngines[InsertEngNr]:hassuffix("activate") SLEngines[InsertEngNr]:shutdown.
            set waitIns to false.
        }

        until not waitIns {
            wait 0.05.
        }

        for i in range(0, SLEngines:length) {
            if SLEngines[i]:hassuffix("activate") {
                SLEngines[i]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
                SLEngines[i]:getmodule("ModuleSEPRaptor"):setfield("actuate limit", 100).
            }
        }

        if EngineFail {
            LogToFile("Insertion Burn: Engine " + InsertEngNr + " failed, switching engine").
            set message1:text to "<b><color=red>Engine (" + (InsertEngNr+1) + ") Failed!</color></b>".
            set message2:text to "<b>Retrying with next Engine..</b>".
            set InsertEngNr to mod(InsertEngNr + 1, SLEngines:length).
            lock InsMaxAccel to max(SLEngines[InsertEngNr]:possiblethrust, 0.001) / ship:mass.
            wait 1.
        }
        else set InsDone to true.
    }

    lock throttle to 0.
    unlock steering.
    unlock InsBVec.
    unlock InsDeltaV.
    unlock InsDVVec.
    unlock InsBurnDuration.
    unlock InsBurnAccel.
    unlock InsMaxAccel.
    rcs off.
    set steeringManager:maxstoppingtime to mST.
    if InsDone LogToFile("Insertion Burn complete: " + round(apoapsis/1000, 1) + "km x " + round(periapsis/1000, 1) + "km").
    else LogToFile("Insertion Burn NOT completed (Engine failures / Abort)").
    ClearInterfaceAndSteering().
    set InsertBurnComplete to true.
}



//-------------------Abort Program----------------------//



Function AbortLaunch {
    if not LandButtonIsRunning {
        unlock steering.
        set AbortLaunchInProgress to true.
        lock throttle to 1.
        rcs on.
        set LaunchButtonIsRunning to false.
        if Boosterconnected {
            if not BoosterSingleEngines BoosterEngines[0]:shutdown.
            else {
                for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
                for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:shutdown.
            }
            wait 0.1.
            HSR[0]:getmodule("ModuleDockingNode"):doaction("undock node", true).
            Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
            wait 0.1.
            if Tank:getmodule("ModuleDockingNode"):hasaction("undock node") {
                Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
            }
            set Boosterconnected to false.
        }
        set runningprogram to "Launch Abort!".
        set cancelconfirmed to false.
        LogToFile("AbortLaunching!!").
        set message1:text to "Emergency Escape from Booster!".
        set message2:text to "".
        set message3:text to "".
        HideEngineToggles(0).

        set message1:style:textcolor to red.
        set launchlabel:style:textcolor to red.
        set cancel:text to "<b>CANCEL</b>".
        InhibitButtons(1, 1, 1).
        ShutDownAllEngines().
        wait 0.001.
        set quickengine2:pressed to true.
        set quickengine3:pressed to true.
        if ship:partsnamed("SEP.23.BOOSTER.HSR"):length > 0 or ship:partsnamed("SEP.25.BOOSTER.HSR"):length > 0 {
            HSR[0]:getmodule("ModuleDockingNode"):doaction("undock node", true).
            HSR[0]:getmodule("ModuleDecouple"):doaction("Decouple", true).
            Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
            wait 0.1.
            if Tank:getmodule("ModuleDockingNode"):hasaction("undock node") {
                Tank:getmodule("ModuleDockingNode"):doaction("undock node", true).
            }
        }
        sCMNTank:activate.
        if apoapsis < 2500 {
            set AbortLaunchMode to "Early AbortLaunch".
            lock steering to heading(90, 85).
        }
        else if apoapsis < 30000 {
            set AbortLaunchMode to "Intermediate AbortLaunch".
            set quickstatus1:pressed to true.
            lock steering to ship:prograde.
        }
        else {
            set AbortLaunchMode to "Late AbortLaunch".
            lock steering to ship:prograde.
        }
        wait 2.
        lock steering to AbortLaunchSteering().

        if AbortLaunchMode = "Early AbortLaunch" {
            LogToFile("Early AbortLaunch").
            set message1:text to "<b>Thrusting away from the Booster..</b>".
            set message3:text to "<b>Venting in Progress..</b>".
            until apoapsis > 30000 or LFShip < FuelVentCutOffValue {}
            ShutDownAllEngines().
            lock throttle to 0.
            set message1:text to "<b>Venting until Main Tanks empty..</b>".
            wait 0.1.
            sCMNTank:activate.
            until LFShip < FuelVentCutOffValue {}
            ShutDownAllEngines().
            wait 0.001.
            ShutDownAllEngines()..
            until verticalspeed < 0 {}
            set message3:text to "".
            ShowHomePage().
            InhibitButtons(0, 1, 1).
            set message1:text to "".
            set message1:style:textcolor to white.
            set message3:text to "<b>Manual Control in 3 seconds..</b>".
            wait 1.
            set message3:text to "<b>Manual Control in 2 seconds..</b>".
            wait 1.
            set message3:text to "<b>Manual Control in 1 seconds..</b>".
            wait 1.
            unlock steering.
            set attitudebutton:pressed to true.
            set message1:text to "".
            set message2:text to "".
            set message3:text to "".
            set AbortLaunchComplete to true.
            set quickattitude2:pressed to true.
        }

        if AbortLaunchMode = "Intermediate AbortLaunch" {
            LogToFile("Intermediate AbortLaunch").
            set message1:text to "<b>Thrusting away from the Booster..</b>".
            set message3:text to "<b>Venting in Progress..</b>".
            until apoapsis > 40000 or LFShip < FuelVentCutOffValue {}
            ShutDownAllEngines().
            lock throttle to 0.
            set message1:text to "<b>Venting until Main Tanks empty..</b>".
            wait 0.1.
            sCMNTank:activate.
            until LFShip < FuelVentCutOffValue {}
            ShutDownAllEngines().
            wait 0.001.
            ShutDownAllEngines()..
            until verticalspeed < 0 {}
            set message3:text to "".
            ShowHomePage().
            InhibitButtons(0, 1, 1).
            set message1:text to "".
            set message1:style:textcolor to white.
            set message3:text to "<b>Manual Control in 3 seconds..</b>".
            wait 1.
            set message3:text to "<b>Manual Control in 2 seconds..</b>".
            wait 1.
            set message3:text to "<b>Manual Control in 1 seconds..</b>".
            wait 1.
            unlock steering.
            set attitudebutton:pressed to true.
            set message1:text to "".
            set message2:text to "".
            set message3:text to "".
            set AbortLaunchComplete to true.
            set quickattitude2:pressed to true.
        }

        if AbortLaunchMode = "Late AbortLaunch" {
            LogToFile("Late AbortLaunch").
            set message1:text to "<b>Thrusting away from the Booster..</b>".
            set message3:text to "<b>Venting in Progress..</b>".
            until apoapsis > 60000 or LFShip < FuelVentCutOffValue {}
            ShutDownAllEngines().
            lock throttle to 0.
            set message1:text to "<b>Venting until Main Tanks empty..</b>".
            wait 0.1.
            sCMNTank:activate.
            until LFShip < FuelVentCutOffValue {}
            ShutDownAllEngines().
            wait 0.001.
            ShutDownAllEngines()..
            until verticalspeed < 0 {}
            set message3:text to "".
            ShowHomePage().
            InhibitButtons(0, 1, 1).
            set message1:text to "".
            set message1:style:textcolor to white.
            set message3:text to "<b>Manual Control in 3 seconds..</b>".
            wait 1.
            set message3:text to "<b>Manual Control in 2 seconds..</b>".
            wait 1.
            set message3:text to "<b>Manual Control in 1 seconds..</b>".
            wait 1.
            unlock steering.
            set attitudebutton:pressed to true.
            set message1:text to "".
            set message2:text to "".
            set message3:text to "".
            set AbortLaunchComplete to true.
            set quickattitude2:pressed to true.
        }

        wait until AbortLaunchComplete.
        LogToFile("AbortLaunch Complete").
        set AbortLaunchInProgress to false.
        ClearInterfaceAndSteering().
    }
}


Function AbortLaunchSteering {
    if AbortLaunchMode = "Early AbortLaunch" {
        if throttle = 1 {
            set result to heading(90, 85).
            set message2:text to "<b>Steering: </b>85° pitch".
        }
        else if verticalspeed > 0 {
            set result to velocity:surface.
            set message2:text to "<b>Steering: </b>Surface Velocity".
        }
        else {
            set result to velocity:surface * R(0, 60, 0).
            set message2:text to "<b>Steering: </b>60° AoA".
            if quickstatus1:pressed = False {
                set quickstatus1:pressed to true.
            }
            rcs on.
        }
    }
    if AbortLaunchMode = "Intermediate AbortLaunch" {
        set result to heading(90, 85).
        set message2:text to "<b>Steering: </b>85° pitch".
    }
    if AbortLaunchMode = "Late AbortLaunch" {
        set result to ship:prograde * R(-10, 0, 0).
        set message2:text to "<b>Steering: </b>Prograde + 10°".
    }
    BackGroundUpdate().
    return result.
}




    
function sendMessage {
    parameter ves, msg.
    set cnx to ves:connection.
    if cnx:isconnected {
        if cnx:sendmessage(msg) {
            if msg = "ping" {}
            else {
                print "message sent: (" + msg + ")".
                if defined message32 {
                    set message32:style:bg to "starship_img/starship_signal_green".
                }
                set LastMessageSentTime to time:seconds.
            }
        }
        else {
            print "message could not be sent!! (" + msg + ")".
            HUDTEXT("Sending a Message failed!", 10, 2, 20, red, false).
            if defined message32 {
                set message32:style:bg to "starship_img/starship_signal_red".
            }
            set LastMessageSentTime to time:seconds.
        }.
    }
    else {
        print "connection could not be established..".
        HUDTEXT("Sending a Message failed due to Connection problems..", 10, 2, 20, red, false).
        if defined message32 {
            set message32:style:bg to "starship_img/starship_signal_red".
        }
        set LastMessageSentTime to time:seconds.
    }
}
//--------------Update Functions------------------------------//
function updatestatusbar {
    if not (StatusBarIsRunning) {
        set StatusBarIsRunning to true.
        for res in ship:resources {
            if res:name = "ElectricCharge" {
                set ELECcap to res:capacity.
            }
        }
        set status1:text to "<b>Active: </b>" + runningprogram.
        if defined status1 {
            if runningprogram = "None" or runningprogram = "Checking System.." or runningprogram = "System OK" {
                set status1:style:textcolor to white.
            }
            else if runningprogram = "Input" or runningprogram = "Override" {
                set status1:style:textcolor to cyan.
            }
            else if runningprogram = "Launch Abort!" or runningprogram = "Self-Test Failed"{
                set status1:style:textcolor to red.
            }
            else {
                set status1:style:textcolor to green.
            }
            if runningprogram = "Launch" and alt:radar > 500 {
                set status1:text to status1:text + " (" + round(altitude/1000, 1) + "km)".
            }
        }
        set LFStep to 0.
        set LFCapStep to 0.
        for res in Tank:resources {
            if res:name = "LiquidFuel" {
                set LFStep to res:amount.
                set LFCapStep to res:capacity.
            }
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane"  {
                set LFStep to res:amount.
                set LFCapStep to res:capacity.
            }
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set OxShip to res:amount.
                set OxShipCap to res:capacity.
            }
            if not (res:enabled) {
                set res:enabled to true.
            }
        }
        if FNBship {
            for res in sCMNTank:resources {
                if res:name = "LiquidFuel" {
                    set LFStep to LFStep + res:amount.
                    set LFCapStep to LFCapStep + res:capacity.
                }
                if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                    set LFStep to LFStep + res:amount.
                    set LFCapStep to LFCapStep + res:capacity.
                }
                if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                    set OxShip to OxShip + res:amount.
                    set OxShipCap to OxShipCap + res:capacity.
                }
            }
            for res in sCH4Tank:resources {
                if res:name = "LiquidFuel" {
                    set LFStep to LFStep + res:amount.
                    set LFCapStep to LFCapStep + res:capacity.
                }
                if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                    set LFStep to LFStep + res:amount.
                    set LFCapStep to LFCapStep + res:capacity.
                }
            }
        }
        if defined HeaderTank {
            for res in HeaderTank:resources {
                if res:name = "LiquidFuel" {
                    set LFStep to LFStep + res:amount.
                    set LFCapStep to LFCapStep + res:capacity.
                }
                if res:name = "LqdMethane" or res:name = "CooledLqdMethane"  {
                    set LFStep to LFStep + res:amount.
                    set LFCapStep to LFCapStep + res:capacity.
                }
                if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                    set OxShip to OxShip + res:amount.
                    set OxShipCap to OxShipCap + res:capacity.
                }
                if not (res:enabled) {
                    set res:enabled to true.
                }
            }
            set FuelMass to (Tank:mass - Tank:drymass) + (HeaderTank:mass - HeaderTank:drymass).
            if FuelMass = 0 {
                set FuelMass to 0.001.
            }
        }
        else {
            set FuelMass to Tank:mass - Tank:drymass.
            if FuelMass = 0 {
                set FuelMass to 0.001.
            }
        }
        set LFShip to LFStep.
        set LFShipCap to LFCapStep.

        if SLEngines[0]:hassuffix("activate") and VACEngines[0]:hassuffix("activate") { 
            if SLEngines[0]:ignition and not (VACEngines[0]:ignition) {
                set EngineISP to 327.
            }
            else if VACEngines[0]:ignition and not (SLEngines[0]:ignition) {
                set EngineISP to 378.
            }
            else if SLEngines[0]:ignition and VACEngines[0]:ignition {
                set EngineISP to 352.5.
            }
            else {
                set EngineISP to 327.
            }
        }
        else {
            //print "2 ENGINES NOT SET CORRECTLY".
            set EngineISP to 327.
        }
        
        if FuelMass = 0 {
            set FuelMass to 0.001.
        }
        if DeltaVCheck and not docked and (ShipMass - FuelMass*1000 > 0) {set currentdeltav to round(9.81 * EngineISP * ln(ShipMass / (ShipMass - (FuelMass * 1000)))).} 
        if currentdeltav > 275 {set status2:style:textcolor to white.}
        else if currentdeltav < 250 {set status2:style:textcolor to red.}
        else {set status2:style:textcolor to yellow.}

        if SLEngines[0]:hassuffix("activate") and VACEngines[0]:hassuffix("activate") { 
            if SLEngines[0]:ignition and not (VACEngines[0]:ignition) {
                set status2:text to "<b>ΔV: </b>" + currentdeltav + "m/s <b><size=12>@SL</size></b>".
            }
            else if VACEngines[0]:ignition and not (SLEngines[0]:ignition) {
                set status2:text to "<b>ΔV: </b>" + currentdeltav + "m/s <b><size=12>@VAC</size></b>".
            }
            else if SLEngines[0]:ignition and VACEngines[0]:ignition {
                set status2:text to "<b>ΔV: </b>" + currentdeltav + "m/s".
            }
            else {
                set status2:text to "<b>ΔV: </b>" + currentdeltav + "m/s <b><size=12>@SL</size></b>".
            }
        }
        else {
            set status2:text to "<b>ΔV: </b>" + currentdeltav + "m/s <b><size=12>@SL</size></b>".
        }

        set bat to round(100 * (ship:electriccharge / ELECcap), 2).
        if bat < 25 and bat > 15 {
            set status3:style:textcolor to yellow.
            set status3:style:bg to "starship_img/starship_battery".
        }
        if bat < 15 {
            set status3:style:textcolor to red.
            set status3:style:bg to "starship_img/starship_battery_red".
        }
        else {
            set status3:style:textcolor to white.
            set status3:style:bg to "starship_img/starship_battery".
        }
        set status3:text to (bat):tostring + "%      ".
        if tooltip:text = "" {
            status1:show().
            status2:show().
            status3:show().
            set tooltip:style:margin:left to 0.
        }
        else {
            if not setting2:pressed {
                status1:hide().
                status2:hide().
                status3:hide().
                set tooltip:style:margin:left to 10.
                tooltip:show().
            }
            else {
                tooltip:hide().
                status1:show().
                status2:show().
                status3:show().
            }
        }
        if homeconnection:isconnected {
            set message32:style:textcolor to white.
            if time:seconds < LastMessageSentTime + 5 {}
            else {
                set message32:style:bg to "starship_img/starship_signal_white".
            }
            if Logging {
                set message32:text to "          COM1/TLM".
            }
            else {
                set message32:text to "          COM1/DLK".
            }
        }
        else {
            set message32:style:textcolor to yellow.
            if time:seconds < LastMessageSentTime + 5 {}
            else {
                set message32:style:bg to "starship_img/starship_signal_grey".
            }
            set message32:text to "          NO COM/-".
        }
        if ShipType = "Crew" {
            if CargoMass = 0 {
                set message12:text to "          " + ship:crew:length + " CREW".
                set message12:style:textcolor to white.
                set message12:style:bg to "starship_img/starship_crew_male_small".
                set message12:style:overflow:right to 0.
            }
            else {
                set message12:text to "          " + ship:crew:length + "           " + round(CargoMass/1000) + "T".
                set message12:style:textcolor to white.
                set message12:style:bg to "starship_img/starship_crew_and_cargo".
                set message12:style:overflow:right to 65.
            }
        }
        else {
            set message12:style:overflow:right to 0.
            if CargoMass = 0 {
                set message12:text to "          0 kg".
                set message12:style:textcolor to grey.
                if ShipType = "Tanker" or ShipType = "Depot" {
                    set message12:style:bg to "starship_img/starship_fuel_grey".
                }
                else {
                    set message12:style:bg to "starship_img/starship_cargo_box_grey".
                }
            }
            else {
                if CargoMass > 100000 {
                    set message12:text to "          " + round(CargoMass / 1000) + " T".
                }
                else {
                    set message12:text to "          " + round(CargoMass) + " kg".
                }
                set message12:style:textcolor to white.
                if ShipType = "Tanker" or ShipType = "Depot" {
                    set message12:style:bg to "starship_img/starship_fuel".
                }
                else {
                    set message12:style:bg to "starship_img/starship_cargo_box".
                }
            }
        }
        if ShipType = "Tanker" or ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1Exp" {
            cargobutton:hide().
        }
        else {
            cargobutton:show().
        }
        if defined watchdog {
            if Watchdog:Mode = "READY" and avionics = 3 {
                if not (TargetOLM = "False") and LandButtonIsRunning {
                    set message22:style:bg to "starship_img/starship_chip_magenta".
                    set message22:style:textcolor to magenta.
                    set message22:text to "          OLM/CH1".
                }
                else {
                    set message22:style:bg to "starship_img/starship_chip".
                    set message22:style:textcolor to white.
                    set message22:text to "          AVNCS 3/3".
                }
            }
            else if avionics = 3 {
                set message22:style:bg to "starship_img/starship_chip_grey".
                set message22:style:textcolor to grey.
            }
            else {
                set message22:style:bg to "starship_img/starship_chip_yellow".
                set message22:style:textcolor to yellow.
            }
        }
        else {
            set message22:style:bg to "starship_img/starship_chip_grey".
            set message22:style:textcolor to white.
        }
        set StatusBarIsRunning to false.
    }
}


function updateStatus {
    if not StatusPageIsRunning {
        set StatusPageIsRunning to true.
        if not (ShipType = "Expendable") and not (ShipType = "Depot") and not (ShipType = "Block1CargoExp") and not (ShipType = "Block1Exp") and not (ShipType = "Block1PEZExp") and not AFTONLY {
            if FLflap:getmodule("ModuleSEPControlSurface"):GetField("Deploy") {
                if defined FL {}
                else {
                    set FL to FLflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle").
                    set FR to FRflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle").
                    set AL to ALflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle").
                    set AR to ARflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle").
                    set FlapAuthority to FLflap:getmodule("ModuleSEPControlSurface"):GetField("authority limiter").
                }
                if defined Fpitch {
                    if SLEngines[0]:ignition {
                        set Fpitch to SLEngines[0]:gimbal:pitchangle * FlapAuthority.
                        set Fyaw to SLEngines[0]:gimbal:yawangle * FlapAuthority.
                        set Froll to SLEngines[0]:gimbal:rollangle * (FlapAuthority / 3).
                    }
                    else {
                        set Fpitch to ship:control:pilotpitch * FlapAuthority.
                        set Fyaw to ship:control:pilotyaw * FlapAuthority.
                        set Froll to ship:control:pilotroll * (FlapAuthority / 3).
                    }
                }
                else {
                    set Fpitch to 0.000001.
                    set Fyaw to 0.
                    set Froll to 0.
                }
                if not FlapsYawEngaged {
                    set Fyaw to 0.
                }

                set FLold to FL.
                set FRold to FR.
                set ALold to AL.
                set ARold to AR.

                set FLchange to - Fpitch + Fyaw - Froll.
                set FRchange to - Fpitch - Fyaw + Froll.
                set ALchange to Fpitch - Fyaw - Froll.
                set ARchange to Fpitch + Fyaw + Froll.

                set FLcommand to FLflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") + FLchange.
                set FRcommand to FRflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") + FRchange.
                set ALcommand to ALflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") + ALchange.
                set ARcommand to ARflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") + ARchange.

                set FL to FLold + ((FLcommand - FLold) / 5).
                set FR to FRold + ((FRcommand - FRold) / 5).
                set AL to ALold + ((ALcommand - ALold) / 5).
                set AR to ARold + ((ARcommand - ARold) / 5).

                set FWDdownlim to FLflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") - FlapAuthority.
                set FWDuplim to FLflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") + FlapAuthority.
                set AFTdownlim to ALflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") - FlapAuthority.
                set AFTuplim to ALflap:getmodule("ModuleSEPControlSurface"):GetField("deploy angle") + FlapAuthority.

                if FL < max(FWDdownlim, 0) {set FL to max(FWDdownlim, 0).} if FL > min(FWDuplim, 78) {set FL to min(FWDuplim, 78).}
                if FR < max(FWDdownlim, 0) {set FR to max(FWDdownlim, 0).} if FR > min(FWDuplim, 78) {set FR to min(FWDuplim, 78).}
                if AL < max(AFTdownlim, 0) {set AL to max(AFTdownlim, 0).} if AL > min(AFTuplim, 70) {set AL to min(AFTuplim, 70).}
                if AR < max(AFTdownlim, 0) {set AR to max(AFTdownlim, 0).} if AR > min(AFTuplim, 70) {set AR to min(AFTuplim, 70).}

                set status1label1:text to round(FL):tostring + "°".
                set status1label3:text to round(FR):tostring + "°".
                set status3label1:text to round(AL):tostring + "°".
                set status3label3:text to round(AR):tostring + "°".
            }
            else {
                set status1label1:text to "0°".
                set status1label3:text to "0°".
                set status3label1:text to "0°".
                set status3label3:text to "0°".
                set status1label1:style:textcolor to white.
                set status1label3:style:textcolor to white.
                set status3label1:style:textcolor to white.
                set status3label3:style:textcolor to white.
                set status1label2:style:textcolor to white.
            }
        }
        else {
            set status1label1:text to "-°".
            set status1label3:text to "-°".
            set status3label1:text to "-°".
            set status3label3:text to "-°".
            set status1label1:style:textcolor to grey.
            set status1label3:style:textcolor to grey.
            set status3label1:style:textcolor to grey.
            set status3label3:style:textcolor to grey.
            set status1label2:style:textcolor to grey.
        }
        set PrevUpdateTime to time:seconds.

        if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" or AFTONLY {
            set status2label2:style:bg to "starship_img/starship_symbol_no_flaps".
        }
        else if FLflap:getmodule("ModuleSEPControlSurface"):GetField("Deploy") = true {
            if runningprogram = "De-orbit & Landing" or runningprogram = "Final Approach" or runningprogram = "Landing" or runningprogram = "After Landing" or runningprogram = "Attitude (Landing Armed)" {
                set status2label2:style:bg to "starship_img/starship_symbol_flaps_magenta".
            }
            else {
                set status2label2:style:bg to "starship_img/starship_symbol_flaps_cyan".
            }
        }
        else {
            set status2label2:style:bg to "starship_img/starship_symbol".
        }

        if ship:status = "PRELAUNCH" or ship:status = "LANDED" {set status1label4:text to "<b>AoA:</b>  0°".}
        else{set status1label4:text to "<b>AoA:</b>  " + round(vang(ship:facing:forevector, velocity:surface), 1) + "°".}
        if altitude < body:atm:height {
            set MachNr to airspeed / (airspeed / (sqrt(2 / 1.4 * max(ship:q, 0.000001) / max(body:atm:altitudepressure(altitude), 0.000001)))).
            if MachNr > 0.5 {
                set status4label4:text to "<b>MACH:</b>  " + round(MachNr, 2).
            }
            else {
                set status4label4:text to "<b>GSPD:</b>  " + round(groundspeed) + "m/s".
            }
        }
        if altitude > 0.75 * body:atm:height {
            set status4label4:text to "<b>OSPD:</b>  " + round(ship:velocity:orbit:mag) + "m/s".
        }
        
        set currVel to SHIP:VELOCITY:ORBIT.
        local timeDelta to time:seconds - prevACCTime.
        if timeDelta <> 0 {
            set totalacc to (currVel:mag - prevVel:mag) * (1 / timeDelta) / 9.81.
            set acc to (currVel - prevVel) * (1 / timeDelta) + UP:FOREVECTOR * (SHIP:BODY:MU / (SHIP:BODY:RADIUS + SHIP:ALTITUDE)^2).
        }
        set prevVel to SHIP:VELOCITY:ORBIT.
        set prevACCTime to TIME:SECONDS.
        set GForce to acc:mag / 9.81.
        if GForce < 0.08 {
            set status3label4:text to "<b>ACC:</b>  " + round(totalacc, 2) + "G".
        }
        else {
            set status3label4:text to "<b>ACC:</b>  " + round(GForce, 2) + "G".
        }
        if GForce > 3.02 and GForce < 4 {set status3label4:style:textcolor to yellow.}
        if GForce > 4 {set status3label4:style:textcolor to red.}
        if GForce < 3.02 {set status3label4:style:textcolor to white.}

        set DynamicQ to 100 * ship:q.
        if DynamicQ > 25 {
            set status2label4:style:textcolor to yellow.
        }
        else {
            set status2label4:style:textcolor to white.
        }
        set status2label4:text to "<b>Q:  </b>" + round(DynamicQ, 2) + "kPa".
        local LQFpct is 100 * (LFShip / LFShipCap).
        local OXpct is 100 * (OxShip / OxShipCap).
        if LQFpct > 10 {set status2label5:style:textcolor to grey.}
        if OXpct > 10 {set status3label5:style:textcolor to grey.}
        if LQFpct < 10 and LQFpct > 6 {set status2label5:style:textcolor to yellow.}
        if OXpct < 10 and OXpct > 6 {set status3label5:style:textcolor to yellow.}
        if LQFpct < 6 {set status2label5:style:textcolor to red.}
        if OXpct < 6 {set status3label5:style:textcolor to red.}
        if OnOrbitalMount {
            if PadB set status1label5:text to "<b>MASS:</b>  " + round(ship:mass - OLM:mass - TowerBase:mass - TowerCore:mass - Mechazilla:mass) + "t".
            else set status1label5:text to "<b>MASS:</b>  " + round(ship:mass - OLM:mass - TowerCore:mass - Mechazilla:mass) + "t".
        }
        else if ShipMass < 999999 {
            set status1label5:text to "<b>MASS:</b>  " + round(ShipMass / 1000, 1) + "t".
        }
        else {
            set status1label5:text to "<b>MASS:</b>  " + round(ShipMass / 1000) + "t".
        }
        set status2label5:text to "<b>" + round(LQFpct, 1) + "% CH4</b>".
        if LQFpct < 20 {
            set status2label4:style:border:h to (LQFpct / 20) * 10.
            set status2label4:style:border:v to (LQFpct / 20) * 10.
            set status3label4:style:border:h to (LQFpct / 20) * 10.
            set status3label4:style:border:v to (LQFpct / 20) * 10.
        }
        else {
            set status2label4:style:border:h to 10.
            set status2label4:style:border:v to 10.
            set status3label4:style:border:h to 10.
            set status3label4:style:border:v to 10.
        }
        set status2label4:style:overflow:right to 25 + (LQFpct * 1.03).
        set status3label5:text to "<b>" + round(OXpct, 1) + "% LOX</b>".
        set status3label4:style:overflow:right to 25 + (OXpct * 1.03).
        set status4label5:text to "<b>VS:</b>  " + round(ship:verticalspeed, 1) + "m/s".
        set StatusPageIsRunning to false.
    }
}


function updateEnginePage {
    if not EnginePageIsRunning {
        set EnginePageIsRunning to true.
        if throttle < 0.2 {
            set throttleborder to (throttle / 0.2) * 10.
        }
        else {
            set throttleborder to 10.
        }
        if Boosterconnected {
            set engine1label1:text to "<b>SH Raptors</b>".
            set engine1label1:tooltip to "33 Super Heavy Raptor Engines".
            set engine1label5:tooltip to "Performance Status of the Super Heavy Raptor Engines".
            set engine1label2:tooltip to "Command Status of the Super Heavy Raptor Engines".
            set engine1label4:tooltip to "".
            set engine2label1:tooltip to "Thrust in kN of the Super Heavy Raptor Engines".
            set engine2label5:tooltip to "% of Fuel Remaining in the Booster CH4 & LOX tanks".
            if not BoosterType:contains("Block3") set boosterfuel to 100 * (bCH4Tank[0]:resources[2]:amount / bCH4Tank[0]:resources[2]:capacity).
            else set boosterfuel to 100 * (bCH4Tank[0]:resources[0]:amount / bCH4Tank[0]:resources[0]:capacity).
            if boosterfuel < 20 {
                set engine2label4:style:border:h to (boosterfuel / 20) * 10.
                set engine2label4:style:border:h to (boosterfuel / 20) * 10.
            }
            else {
                set engine2label4:style:border:h to 10.
                set engine2label4:style:border:h to 10.
            }
            set engine2label4:style:overflow:right to 39 + round(boosterfuel).
            set engine2label5:text to "<b>" + round(boosterfuel) + "% <size=12>CH4/LOX</size></b>".
            if BoosterEngines[0]:ignition and BoosterEngines[0]:thrust > 0 {
                set engine2label3:style:bg to "starship_img/booster_active".
                set engine1label1:style:textcolor to green.
                set engine1label2:style:textcolor to green.
                set engine1label2:text to "ON".
                set engine3label1:style:textcolor to magenta.
                set engine3label2:style:textcolor to magenta.
                set engine3label4:style:textcolor to magenta.
                set engine3label5:style:textcolor to magenta.
                set engine3label2:text to round(BoosterEngines[0]:gimbal:pitchangle * BoosterEngines[0]:gimbal:range) + "°".
                set engine3label4:text to round(BoosterEngines[0]:gimbal:yawangle * BoosterEngines[0]:gimbal:range) + "°".
                set engine2label1:text to round(BoosterEngines[0]:thrust):tostring + " kN".
                set engine2label1:style:overflow:right to min(-100 + (100 * (BoosterEngines[0]:thrust / max(BoosterEngines[0]:availablethrust, 0.000001))), 0).
                set engine2label1:style:border:h to throttleborder.
                set engine2label1:style:border:v to throttleborder.
                set engine1label5:text to "<b>33/33 OK</b>".
                set engine1label5:style:textcolor to green.
            }
            else if BoosterEngines[0]:ignition {
                set engine2label3:style:bg to "starship_img/booster_ready".
                set engine1label1:style:textcolor to cyan.
                set engine1label2:style:textcolor to cyan.
                set engine1label2:text to "SBY".
                set engine3label1:style:textcolor to magenta.
                set engine3label2:style:textcolor to magenta.
                set engine3label4:style:textcolor to magenta.
                set engine3label5:style:textcolor to magenta.
                set engine3label2:text to round(BoosterEngines[0]:gimbal:pitchangle * SLEngines[0]:gimbal:range) + "°".
                set engine3label4:text to round(BoosterEngines[0]:gimbal:yawangle * SLEngines[0]:gimbal:range) + "°".
                set engine2label1:text to round(BoosterEngines[0]:thrust):tostring + " kN".
                set engine2label1:style:overflow:right to -100.
                set engine2label1:style:border:h to 0.
                set engine2label1:style:border:v to 0.
                set engine1label5:text to "<b>33/33 Ready</b>".
                set engine1label5:style:textcolor to cyan.
            }
            else {
                set engine2label3:style:bg to "starship_img/booster_off".
                set engine1label1:style:textcolor to grey.
                set engine1label2:style:textcolor to grey.
                set engine1label2:text to "OFF".
                set engine3label1:style:textcolor to grey.
                set engine3label2:style:textcolor to grey.
                set engine3label4:style:textcolor to grey.
                set engine3label5:style:textcolor to grey.
                set engine2label1:text to round(BoosterEngines[0]:thrust):tostring + " kN".
                set engine2label1:style:overflow:right to -100.
                set engine2label1:style:border:h to 0.
                set engine2label1:style:border:v to 0.
                set engine3label2:text to "-".
                set engine3label4:text to "-".
                set engine1label5:text to "0/33 Ready".
                set engine1label5:style:textcolor to grey.
            }
        }
        else {
            set engine1label1:text to "<b>SL Raptors</b>".
            set engine1label5:text to "<b>VAC Raptors</b>".
            set engine1label1:tooltip to "Inner 3 Sea-Level Raptor Engines".
            set engine1label5:tooltip to "Outer 6 Vacuum Raptor Engines".
            set engine1label2:tooltip to "Status of the Sea-Level Raptor Engines".
            set engine1label4:tooltip to "Status of the Vacuum Raptor Engines".
            set engine2label1:tooltip to "Thrust in kN of the Sea-Level Raptor Engines".
            set engine2label5:tooltip to "Thrust in kN of the Vacuum Raptor Engines".
            if not SHipType:contains("SN") if SLEngines[0]:ignition = false and VACEngines[0]:ignition = false and not (FourVacBrakingBurn) and not (TwoVacEngineLanding) {
                if ship:control:translation:z > 0 or ship:control:pilottranslation:z > 0 {
                    if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                        set engine2label3:style:bg to "starship_img/starship_noflaps_rcs".
                    }
                    else if NrOfVacEngines = 6 {
                        set engine2label3:style:bg to "starship_img/starship_9engine_rcs".
                    }
                    if NrOfVacEngines = 3 {
                        set engine2label3:style:bg to "starship_img/starship_6engine_rcs".
                    }
                }
                else {
                    if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                        set engine2label3:style:bg to "starship_img/starship_noflaps_none_active".
                    }
                    else if NrOfVacEngines = 6 {
                        set engine2label3:style:bg to "starship_img/starship_9engine_none_active".
                    }
                    if NrOfVacEngines = 3 {
                        set engine2label3:style:bg to "starship_img/starship_6engine_none_active".
                    }
                }
                set engine1label1:style:textcolor to white.
                set engine1label5:style:textcolor to white.
                set engine1label2:style:textcolor to grey.
                set engine1label2:text to "OFF".
                set engine1label4:style:textcolor to grey.
                set engine1label4:text to "OFF".
                set engine3label1:style:textcolor to grey.
                set engine3label2:style:textcolor to grey.
                set engine3label4:style:textcolor to grey.
                set engine3label5:style:textcolor to grey.
                set engine3label2:text to "-".
                set engine3label4:text to "-".
                set engine2label1:text to "SBY".
                set engine2label1:style:overflow:right to -100.
                set engine2label1:style:border:h to 0.
                set engine2label1:style:border:v to 0.
                set engine2label4:style:border:h to 0.
                set engine2label4:style:border:v to 0.
                set engine2label5:text to "SBY".
                if EngineTogglesHidden {
                    set engine2label4:style:overflow:right to 39.
                }
                else {
                    set engine2label4:style:overflow:right to 10.
                }
            }
            if not SHipType:contains("SN") if SLEngines[0]:ignition = true and VACEngines[0]:ignition = false {
                if SLEngines[0]:thrust > 0 {
                    if SLEngines[1]:ignition = true and SLEngines[2]:ignition = true {
                        if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                            set engine2label3:style:bg to "starship_img/starship_noflaps_sl_active".
                        }
                        else if NrOfVacEngines = 6 {
                            set engine2label3:style:bg to "starship_img/starship_9engine_sl_active".
                        }
                        if NrOfVacEngines = 3 {
                            set engine2label3:style:bg to "starship_img/starship_6engine_sl_active".
                        }
                    }
                    else if SLEngines[2]:ignition = true {
                        if NrOfVacEngines = 6 {
                            set engine2label3:style:bg to "starship_img/starship_9engine_2sl_active".
                        }
                        if NrOfVacEngines = 3 {
                            set engine2label3:style:bg to "starship_img/starship_6engine_2sl_active".
                        }
                    }
                    else {
                        if NrOfVacEngines = 6 {
                            set engine2label3:style:bg to "starship_img/starship_9engine_1sl_active".
                        }
                        if NrOfVacEngines = 3 {
                            set engine2label3:style:bg to "starship_img/starship_6engine_1sl_active".
                        }
                    }
                }
                else {
                    if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                        set engine2label3:style:bg to "starship_img/starship_noflaps_sl_ready".
                    }
                    else if NrOfVacEngines = 6 {
                        set engine2label3:style:bg to "starship_img/starship_9engine_sl_ready".
                    }
                    if NrOfVacEngines = 3 {
                        set engine2label3:style:bg to "starship_img/starship_6engine_sl_ready".
                    }
                }
                set engine1label1:style:textcolor to cyan.
                set engine1label5:style:textcolor to white.
                set engine1label2:style:textcolor to cyan.
                set engine1label2:text to "ON".
                set engine1label4:style:textcolor to grey.
                set engine1label4:text to "OFF".
                set engine3label1:style:textcolor to magenta.
                set engine3label2:style:textcolor to magenta.
                set engine3label4:style:textcolor to magenta.
                set engine3label5:style:textcolor to magenta.
                set engine3label2:text to round(SLEngines[0]:gimbal:pitchangle * SLEngines[0]:gimbal:range) + "°".
                set engine3label4:text to round(SLEngines[0]:gimbal:yawangle * SLEngines[0]:gimbal:range) + "°".
                if SLEngines[1]:ignition = true and SLEngines[2]:ignition = true {
                    set engine2label1:text to round(3 * SLEngines[0]:thrust):tostring + " kN".
                }
                else if SLEngines[2]:ignition = true {
                    set engine2label1:text to round(2 * SLEngines[0]:thrust):tostring + " kN".
                }
                else {
                    set engine2label1:text to round(1 * SLEngines[0]:thrust):tostring + " kN".
                }
                set engine2label1:style:overflow:right to min(-100 + (100 * (SLEngines[0]:thrust / max(SLEngines[0]:availablethrust, 0.000001))), 0).
                set engine2label1:style:border:h to throttleborder.
                set engine2label1:style:border:v to throttleborder.
                set engine2label4:style:border:h to 0.
                set engine2label4:style:border:v to 0.
                if EngineTogglesHidden {
                    set engine2label4:style:overflow:right to 39.
                }
                else {
                    set engine2label4:style:overflow:right to 10.
                }
                set engine2label5:text to "SBY".
            }
            if not SHipType:contains("SN") if SLEngines[0]:ignition = false and VACEngines[0]:ignition = true or FourVacBrakingBurn or TwoVacEngineLanding {
                if throttle > 0 {
                    if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                        set engine2label3:style:bg to "starship_img/starship_noflaps_vac_active".
                    }
                    else if NrOfVacEngines = 6 {
                        if FourVacBrakingBurn {
                            set engine2label3:style:bg to "starship_img/starship_9engine_4vac_active".
                        }
                        else if TwoVacEngineLanding {
                            set engine2label3:style:bg to "starship_img/starship_9engine_2vac_active".
                        }
                        else {
                            set engine2label3:style:bg to "starship_img/starship_9engine_vac_active".
                        }
                    }
                    else {
                        set engine2label3:style:bg to "starship_img/starship_6engine_vac_active".
                    }
                }
                else {
                    if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                        set engine2label3:style:bg to "starship_img/starship_noflaps_vac_ready".
                    }
                    else if NrOfVacEngines = 6 {
                        if FourVacBrakingBurn {
                            set engine2label3:style:bg to "starship_img/starship_9engine_4vac_ready".
                        }
                        else if TwoVacEngineLanding {
                            set engine2label3:style:bg to "starship_img/starship_9engine_2vac_ready".
                        }
                        else {
                            set engine2label3:style:bg to "starship_img/starship_9engine_vac_ready".
                        }
                    }
                    else {
                        set engine2label3:style:bg to "starship_img/starship_6engine_vac_ready".
                    }
                }
                set engine1label1:style:textcolor to white.
                set engine1label5:style:textcolor to cyan.
                set engine1label2:style:textcolor to grey.
                set engine1label2:text to "OFF".
                set engine1label4:style:textcolor to cyan.
                set engine1label4:text to "ON".
                set engine3label1:style:textcolor to grey.
                set engine3label2:style:textcolor to grey.
                set engine3label4:style:textcolor to grey.
                set engine3label5:style:textcolor to grey.
                set engine3label2:text to "-".
                set engine3label4:text to "-".
                set engine2label1:text to "SBY".
                set engine2label1:style:border:h to 0.
                set engine2label1:style:border:v to 0.
                set engine2label4:style:border:h to throttleborder.
                set engine2label4:style:border:v to throttleborder.
                set engine2label1:style:overflow:right to -100.
                if FourVacBrakingBurn {
                    set engine2label5:text to round(throttle * 4 * VACEngines[0]:availablethrust):tostring + " kN".
                }
                else if TwoVacEngineLanding {
                    set engine2label5:text to round(2 * FinalDescentEngines[0]:thrust):tostring + " kN".
                }
                else {
                    if NrOfVacEngines > 0 if VACEngines[0]:hassuffix("activate") set engine2label5:text to round(NrOfVacEngines * VACEngines[0]:thrust):tostring + " kN".
                }
                if EngineTogglesHidden {
                    set engine2label4:style:overflow:right to min(39 + (100 * min(throttle, 1)), 139).
                }
                else {
                    set engine2label4:style:overflow:right to min(10 + (100 * min(throttle, 1)), 110).
                }
            }
            if not SHipType:contains("SN") if SLEngines[0]:ignition = true and VACEngines[0]:ignition = true {
                if SLEngines[0]:thrust > 0 {
                    if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                        set engine2label3:style:bg to "starship_img/starship_noflaps_all_active".
                    }
                    else if NrOfVacEngines = 6 {
                        set engine2label3:style:bg to "starship_img/starship_9engine_all_active".
                    }
                    if NrOfVacEngines = 3 {
                        set engine2label3:style:bg to "starship_img/starship_6engine_all_active".
                    }
                }
                else {
                    if ShipType = "Depot" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" {
                        set engine2label3:style:bg to "starship_img/starship_noflaps_all_ready".
                    }
                    else if NrOfVacEngines = 6 {
                        set engine2label3:style:bg to "starship_img/starship_9engine_all_ready".
                    }
                    if NrOfVacEngines = 3 {
                        set engine2label3:style:bg to "starship_img/starship_6engine_all_ready".
                    }
                }
                set engine1label1:style:textcolor to cyan.
                set engine1label5:style:textcolor to cyan.
                set engine1label2:style:textcolor to cyan.
                set engine1label2:text to "ON".
                set engine1label4:style:textcolor to cyan.
                set engine1label4:text to "ON".
                set engine3label1:style:textcolor to magenta.
                set engine3label2:style:textcolor to magenta.
                set engine3label4:style:textcolor to magenta.
                set engine3label5:style:textcolor to magenta.
                set engine3label2:text to round(SLEngines[0]:gimbal:pitchangle * SLEngines[0]:gimbal:range) + "°".
                set engine3label4:text to round(SLEngines[0]:gimbal:yawangle * SLEngines[0]:gimbal:range) + "°".
                set engine2label1:text to round(3 * SLEngines[0]:thrust):tostring + " kN".
                set engine2label1:style:border:h to throttleborder.
                set engine2label1:style:border:v to throttleborder.
                set engine2label4:style:border:h to throttleborder.
                set engine2label4:style:border:v to throttleborder.
                set engine2label1:style:overflow:right to min(-100 + (100 * (SLEngines[0]:thrust / max(SLEngines[0]:availablethrust, 0.000001))), 0).
                set engine2label5:text to round(3 * VACEngines[0]:thrust):tostring + " kN".
                if EngineTogglesHidden {
                    set engine2label4:style:overflow:right to min(39 + (100 * (VACEngines[0]:thrust / max(VACEngines[0]:availablethrust, 0.000001))), 139).
                }
                else {
                    set engine2label4:style:overflow:right to min(10 + (100 * (VACEngines[0]:thrust / max(VACEngines[0]:availablethrust, 0.000001))), 110).
                }
            }
        }
        set EnginePageIsRunning to false.
    }
}


function updateOrbit {
    if not OrbitPageIsRunning {
        set OrbitPageIsRunning to true.
        if ship:orbit:hasnextpatch {
            set period to 0.
        }
        else {
            set period to ship:orbit:period.
        }
        if ship:status = "LANDED" or ship:status = "PRELAUNCH" or ship:status = "SPLASHED" {
            set orbit1label1:text to "<b>Apoapsis:    -</b>".
            set orbit2label1:text to "<b>Periapsis:    -</b>".
            set orbit3label1:text to "<b>Period:         -</b>".
            set orbit1label2:text to "<b>Time to Ap:    -</b>".
            set orbit2label2:text to "<b>Time to Pe:    -</b>".
            set orbit3label2:text to "<b>Inclination:    -</b>".
        }
        else {
            if apoapsis > 9999999 {
                set orbit1label1:text to "<b>Apoapsis: </b>" + round(apoapsis / 1000) + "km".
            }
            else {
                set orbit1label1:text to "<b>Apoapsis: </b>" + round(apoapsis / 1000, 3) + "km".
            }
            if periapsis > 9999999 {
                set orbit2label1:text to "<b>Periapsis: </b>" + round(periapsis / 1000) + "km".
            }
            else {
                set orbit2label1:text to "<b>Periapsis: </b>" + round(periapsis / 1000, 3) + "km".
            }
            set orbit3label1:text to "<b>Period: </b>" + timeSpanCalculator(period).
            set orbit1label2:text to "<b>Time to Ap: </b>" + timeSpanCalculator(eta:apoapsis).
            set orbit2label2:text to "<b>Time to Pe: </b>" + timeSpanCalculator(eta:periapsis).
            set orbit3label2:text to "<b>Inclination: </b>" + round(ship:orbit:inclination, 3) + "°".
        }
        if hasnode {
            set orbit1label3:text to "       <b>" + timeSpanCalculator(nextnode:eta) + "</b>".
            set orbit2label3:text to "<b>ΔV: " + round(nextnode:deltav:mag, 1) + "m/s</b>".
            set orbit1label3:style:bg to "starship_img/starship_maneuver_node".
            set orbit1label3:style:textcolor to magenta.
            set orbit2label3:style:textcolor to magenta.}
        else {
            set orbit1label3:text to "".
            set orbit2label3:text to "<b>  -</b>".
            set orbit1label3:style:bg to "starship_img/starship_maneuver_node_grey".
            set orbit1label3:style:textcolor to grey.
            set orbit2label3:style:textcolor to grey.}
        if homeconnection:isconnected {
            if body:name = "Kerbin" {
                if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_kerbin_landed".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed > 0 or ship:status = "FLYING" and verticalspeed > 0 or LaunchButtonIsRunning {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_kerbin_launch".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed < 0 or ship:status = "FLYING" and verticalspeed < 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_kerbin_reentry".
                }
                else {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_kerbin".
                }
                set orbit3label3:style:textcolor to cyan.
                set orbit3label3:style:bg to "starship_img/starship_comms_cyan".
                set orbit3label3:text to "<b>      GPS/GPS</b>".
            }
            else if body:name = "Earth" {
                if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_earth_landed".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed > 0 or ship:status = "FLYING" and verticalspeed > 0 or LaunchButtonIsRunning {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_earth_launch".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed < 0 or ship:status = "FLYING" and verticalspeed < 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_earth_reentry".
                }
                else {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_earth".
                }
                set orbit3label3:style:textcolor to cyan.
                set orbit3label3:style:bg to "starship_img/starship_comms_cyan".
                set orbit3label3:text to "<b>      GPS/GPS</b>".
            }
            else if body:name = "Duna" {
                if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_duna_landed".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed > 0 or ship:status = "FLYING" and verticalspeed > 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_duna_launch".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed < 0 or ship:status = "FLYING" and verticalspeed < 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_duna_reentry".
                }
                else {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_duna".
                }
                set orbit3label3:style:textcolor to white.
                set orbit3label3:style:bg to "starship_img/starship_comms_celestial_nav".
                set orbit3label3:text to "<b>      CBN/CBN</b>".
            }
            else if body:name = "Mars" {
                if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mars_landed".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed > 0 or ship:status = "FLYING" and verticalspeed > 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mars_launch".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed < 0 or ship:status = "FLYING" and verticalspeed < 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mars_reentry".
                }
                else {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mars".
                }
                set orbit3label3:style:textcolor to white.
                set orbit3label3:style:bg to "starship_img/starship_comms_celestial_nav".
                set orbit3label3:text to "<b>      CBN/CBN</b>".
            }
            else if body:name = "Mun" {
                if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mun_landed".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed > 0 or ship:status = "FLYING" and verticalspeed > 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mun_launch".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed < 0 or ship:status = "FLYING" and verticalspeed < 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mun_reentry".
                }
                else {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_mun".
                }
                set orbit3label3:style:textcolor to cyan.
                set orbit3label3:style:bg to "starship_img/starship_comms_cyan".
                set orbit3label3:text to "<b>      GPS/CBN</b>".
            }
            else if body:name = "Moon" {
                if ship:status = "LANDED" or ship:status = "PRELAUNCH" {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_moon_landed".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed > 0 or ship:status = "FLYING" and verticalspeed > 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_moon_launch".
                }
                else if ship:status = "SUB_ORBITAL" and verticalspeed < 0 or ship:status = "FLYING" and verticalspeed < 0 {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_moon_reentry".
                }
                else {
                    set orbit1label2:style:bg to "starship_img/orbit_page_background_moon".
                }
                set orbit3label3:style:textcolor to cyan.
                set orbit3label3:style:bg to "starship_img/starship_comms_cyan".
                set orbit3label3:text to "<b>      GPS/CBN</b>".
            }
            else {
                set orbit1label2:style:bg to "starship_img/orbit_page_background_transfer".
                set orbit3label3:style:textcolor to white.
                set orbit3label3:style:bg to "starship_img/starship_comms_celestial_nav".
                set orbit3label3:text to "<b>      CBN/CBN</b>".
            }
        }
        else {
            set orbit1label2:style:bg to "starship_img/orbit_page_background_unknown_transfer".
            set orbit3label3:style:textcolor to yellow.
            set orbit3label3:style:bg to "starship_img/starship_comms_grey".
            set orbit3label3:text to "<b>      IRS/IRS</b>".
        }
        set OrbitPageIsRunning to false.
    }
}


function updateCrew {
    if not CrewPageIsRunning {
        set CrewPageIsRunning to true.
        set CrewList to ship:crew.
        if CrewList:length > 0 {
            if CrewList[0]:gender = "male" {
                set crew1label1:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label1:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label1:text to CrewList[0]:name:split(" ")[0].
            set crew2label1:text to "".
            set crew2label1:style:bg to FindExperience(CrewList[0]:experience).
            if CrewList[0]:trait  = "Pilot" {
                set crew3label1:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[0]:trait  = "Engineer" {
                set crew3label1:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[0]:trait  = "Scientist" {
                set crew3label1:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label1:style:bg to "starship_img/starship_crew_grey".
            set crew2label1:text to "<b>1</b>".
            set crew3label1:style:bg to "".
            set crew2label1:style:bg to "".
            set crew1label1:text to "".
            set crew3label1:text to "".
        }
        if CrewList:length > 1 {
            if CrewList[1]:gender = "male" {
                set crew1label2:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label2:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label2:text to CrewList[1]:name:split(" ")[0].
            set crew2label2:text to "".
            set crew2label2:style:bg to FindExperience(CrewList[1]:experience).
            if CrewList[1]:trait  = "Pilot" {
                set crew3label2:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[1]:trait  = "Engineer" {
                set crew3label2:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[1]:trait  = "Scientist" {
                set crew3label2:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label2:style:bg to "starship_img/starship_crew_grey".
            set crew2label2:text to "<b>2</b>".
            set crew3label2:style:bg to "".
            set crew2label2:style:bg to "".
            set crew1label2:text to "".
            set crew3label2:text to "".
        }
        if CrewList:length > 2 {
            if CrewList[2]:gender = "male" {
                set crew1label3:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label3:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label3:text to CrewList[2]:name:split(" ")[0].
            set crew2label3:text to "".
            set crew2label3:style:bg to FindExperience(CrewList[2]:experience).
            if CrewList[2]:trait  = "Pilot" {
                set crew3label3:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[2]:trait  = "Engineer" {
                set crew3label3:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[2]:trait  = "Scientist" {
                set crew3label3:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label3:style:bg to "starship_img/starship_crew_grey".
            set crew2label3:text to "<b>3</b>".
            set crew3label3:style:bg to "".
            set crew2label3:style:bg to "".
            set crew1label3:text to "".
            set crew3label3:text to "".
        }
        if CrewList:length > 3 {
            if CrewList[3]:gender = "male" {
                set crew1label4:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label4:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label4:text to CrewList[3]:name:split(" ")[0].
            set crew2label4:text to "".
            set crew2label4:style:bg to FindExperience(CrewList[3]:experience).
            if CrewList[3]:trait  = "Pilot" {
                set crew3label4:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[3]:trait  = "Engineer" {
                set crew3label4:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[3]:trait  = "Scientist" {
                set crew3label4:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label4:style:bg to "starship_img/starship_crew_grey".
            set crew2label4:text to "<b>4</b>".
            set crew3label4:style:bg to "".
            set crew2label4:style:bg to "".
            set crew1label4:text to "".
            set crew3label4:text to "".
        }
        if CrewList:length > 4 {
            if CrewList[4]:gender = "male" {
                set crew1label5:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label5:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label5:text to CrewList[4]:name:split(" ")[0].
            set crew2label5:text to "".
            set crew2label5:style:bg to FindExperience(CrewList[4]:experience).
            if CrewList[4]:trait  = "Pilot" {
                set crew3label5:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[4]:trait  = "Engineer" {
                set crew3label5:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[4]:trait  = "Scientist" {
                set crew3label5:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label5:style:bg to "starship_img/starship_crew_grey".
            set crew2label5:text to "<b>5</b>".
            set crew3label5:style:bg to "".
            set crew2label5:style:bg to "".
            set crew1label5:text to "".
            set crew3label5:text to "".
        }
        if CrewList:length > 5 {
            if CrewList[5]:gender = "male" {
                set crew1label6:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label6:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label6:text to CrewList[5]:name:split(" ")[0].
            set crew2label6:text to "".
            set crew2label6:style:bg to FindExperience(CrewList[5]:experience).
            if CrewList[5]:trait  = "Pilot" {
                set crew3label6:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[5]:trait  = "Engineer" {
                set crew3label6:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[5]:trait  = "Scientist" {
                set crew3label6:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label6:style:bg to "starship_img/starship_crew_grey".
            set crew2label6:text to "<b>6</b>".
            set crew3label6:style:bg to "".
            set crew2label6:style:bg to "".
            set crew1label6:text to "".
            set crew3label6:text to "".
        }
        if CrewList:length > 6 {
            if CrewList[6]:gender = "male" {
                set crew1label7:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label7:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label7:text to CrewList[6]:name:split(" ")[0].
            set crew2label7:text to "".
            set crew2label7:style:bg to FindExperience(CrewList[6]:experience).
            if CrewList[6]:trait  = "Pilot" {
                set crew3label7:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[6]:trait  = "Engineer" {
                set crew3label7:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[6]:trait  = "Scientist" {
                set crew3label7:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label7:style:bg to "starship_img/starship_crew_grey".
            set crew2label7:text to "<b>7</b>".
            set crew3label7:style:bg to "".
            set crew2label7:style:bg to "".
            set crew1label7:text to "".
            set crew3label7:text to "".
        }
        if CrewList:length > 7 {
            if CrewList[7]:gender = "male" {
                set crew1label8:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label8:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label8:text to CrewList[7]:name:split(" ")[0].
            set crew2label8:text to "".
            set crew2label8:style:bg to FindExperience(CrewList[7]:experience).
            if CrewList[7]:trait  = "Pilot" {
                set crew3label8:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[7]:trait  = "Engineer" {
                set crew3label8:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[7]:trait  = "Scientist" {
                set crew3label8:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label8:style:bg to "starship_img/starship_crew_grey".
            set crew2label8:text to "<b>8</b>".
            set crew3label8:style:bg to "".
            set crew2label8:style:bg to "".
            set crew1label8:text to "".
            set crew3label8:text to "".
        }
        if CrewList:length > 8 {
            if CrewList[8]:gender = "male" {
                set crew1label9:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label9:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label9:text to CrewList[8]:name:split(" ")[0].
            set crew2label9:text to "".
            set crew2label9:style:bg to FindExperience(CrewList[8]:experience).
            if CrewList[8]:trait  = "Pilot" {
                set crew3label9:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[8]:trait  = "Engineer" {
                set crew3label9:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[8]:trait  = "Scientist" {
                set crew3label9:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label9:style:bg to "starship_img/starship_crew_grey".
            set crew2label9:text to "<b>9</b>".
            set crew3label9:style:bg to "".
            set crew2label9:style:bg to "".
            set crew1label9:text to "".
            set crew3label9:text to "".
        }
        if CrewList:length > 9 {
            if CrewList[9]:gender = "male" {
                set crew1label10:style:bg to "starship_img/starship_crew_male".
            }
            else {
                set crew1label10:style:bg to "starship_img/starship_crew_female".
            }
            set crew3label10:text to CrewList[9]:name:split(" ")[0].
            set crew2label10:text to "".
            set crew2label10:style:bg to FindExperience(CrewList[9]:experience).
            if CrewList[9]:trait  = "Pilot" {
                set crew3label10:style:bg to "starship_img/starship_crew_pilot".
            }
            if CrewList[9]:trait  = "Engineer" {
                set crew3label10:style:bg to "starship_img/starship_crew_engineer".
            }
            if CrewList[9]:trait  = "Scientist" {
                set crew3label10:style:bg to "starship_img/starship_crew_scientist".
            }
        }
        else {
            set crew1label10:style:bg to "starship_img/starship_crew_grey".
            set crew2label10:text to "<b>10</b>".
            set crew3label10:style:bg to "".
            set crew2label10:style:bg to "".
            set crew1label10:text to "".
            set crew3label10:text to "".
        }
        if time:seconds > prevFanTime + 0.5 {
            if fan {
                set crewlabel6:style:bg to "starship_img/fan_spinning_1".
                set fan to false.
            }
            else {
                set crewlabel6:style:bg to "starship_img/fan_spinning_2".
                set fan to true.
            }
            set TempPressVariations to time:seconds / 3600 - floor(time:seconds / 3600).
            set TempPressVariations to sin(TempPressVariations * 360).
            set crewlabel2:text to "<b>P:  <color=green>" + round(99.2 + (1.5 * TempPressVariations), 1) + " kPa</color></b>".
            set crewlabel3:text to "<b>T:   <color=green>" + round(22.3 - (1.5 * TempPressVariations), 1) + "°c</color></b>".
            if TempPressVariations > 0.5 and TempPressVariations < 0.75 {
                set crewlabel5:text to "<b>AQM:  <color=yellow>MED</color></b>".
            }
            else {
                set crewlabel5:text to "<b>AQM:  <color=green>OK</color></b>".
            }
            set prevFanTime to time:seconds.
        }
        set CrewPageIsRunning to false.
    }
}


function FindExperience {
    parameter experience.
    if experience = 0 {
        return "".
    }
    if experience = 1 {
        return "starship_img/starship_crew_1star".
    }
    if experience = 2 {
        return "starship_img/starship_crew_2star".
    }
    if experience = 3 {
        return "starship_img/starship_crew_3star".
    }
    if experience = 4 {
        return "starship_img/starship_crew_4star".
    }
    if experience = 5 {
        return "starship_img/starship_crew_5star".
    }
}



function BackGroundUpdate {
    if not BGUisRunning {
        set BGUisRunning to true.
        if prevCalcTime + 0.1 < time:seconds {
            SendPing().
            updatestatusbar().
            if not HotstageSwitch SetPlanetData().
            if ShipIsDocked {
                if Tank:getmodule("ModuleDockingNode"):hasevent("undock") {
                    if time:seconds - TimeSinceDock > 10 and not (TimeSinceDock = "0") {
                        InhibitButtons(0, 1, 0).
                        set cancel:text to "<b>UNDOCK</b>".
                        //print ship:dockingports[0]:partner.
                    }
                    else if TimeSinceDock = "0" {
                        set TimeSinceDock to time:seconds.
                    }
                }
                else if not ClosingIsRunning {
                    InhibitButtons(0, 1, 1).
                    set cancel:text to "<b>CANCEL</b>".
                }
                set ShipWasDocked to true.
            }
            else if ShipWasDocked {
                InhibitButtons(0, 1, 1).
                set cancel:text to "<b>CANCEL</b>".
                set ShipWasDocked to false.
            }
            if not (KUniverse:activevessel = PrevActiveStatus) {
                SetInterfaceLocation().
            }
            set PrevActiveStatus to KUniverse:activevessel.
            if ship:crew:length <> 0 and not CrewOnboard {
                set CrewOnboard to true.
                crewbutton:show().
            }
            else if ship:crew:length = 0 {
                set CrewOnboard to false.
                crewbutton:hide().
                set crewbutton:pressed to false.
            }
            if LaunchButtonIsRunning or LandButtonIsRunning or AttitudeIsRunning {
                maneuverbutton:hide().
                towerbutton:hide().
                scalebutton:hide().
                ScaleUI:hide().
                if AttitudeIsRunning {
                    if landbutton:visible {
                        landbutton:hide().
                        landlabel:show().
                    }
                }
            }
            else {
                if ship:status = "PRELAUNCH" or ship:status = "LANDED" or alt:radar < 200 {
                    if landbutton:visible {
                        landbutton:hide().
                        landlabel:show().
                    }
                    list targets in tlist.
                    for tgt in tlist {
                        if tgt:name:contains("OrbitalLaunchMount") and tgt:distance < 1800 and not (LaunchButtonIsRunning) and not (LandButtonIsRunning) or ship:partstitled("Starship Orbital Launch Mount"):length > 0 or ship:partstitled("Starship Orbital Launch Mount 2"):length > 0 {
                            towerbutton:show().
                            set TargetOLM to tgt:name.
                            break.
                        }
                    }
                    if TargetOLM = "False" {
                        towerbutton:hide().
                    }
                }
                else if landlabel:visible {
                    landlabel:hide().
                    landbutton:show().
                }
                if ship:status = "ORBITING" or ship:status = "ESCAPING" or ship:status = "SUB_ORBITAL" and apoapsis > 10000 or ship:status = "FLYING" and apoapsis > 50000 {
                    maneuverbutton:show().
                    if launchbutton:visible {
                        launchbutton:hide().
                        launchlabel:show().
                    }
                }
                else {
                    maneuverbutton:hide().
                    if launchlabel:visible {
                        launchlabel:hide().
                        launchbutton:show().
                    }
                }
            }
            if ship:body:atm:exists and not (ship:status = "PRELAUNCH") and not (ship:status = "LANDED") and alt:radar > 1000 {
                attitudebutton:show().
            }
            else {
                attitudebutton:hide().
            }
            set prevCalcTime to time:seconds.
        }
        if orbitbutton:pressed {updateOrbit().}
        if statusbutton:pressed {updateStatus().}
        if enginebutton:pressed {updateEnginePage().}
        if cargobutton:pressed {updateCargoPage().}
        if crewbutton:pressed {updateCrew().}
        if towerbutton:pressed {updateTower().}
        if maneuverbutton:pressed {updateManeuver().}
        set BGUisRunning to false.
    }
}





function setflaps {
    parameter angleFwd, angleAft, deploy, authority.
    set FlapLastFwd to angleFwd.  set FlapLastAft to angleAft.  set FlapLastDeploy to deploy.  set FlapLastAuth to authority.
    if not (ShipType = "Expendable") and not (ShipType = "Depot") and not (ShipType = "Block1CargoExp") and not (ShipType = "Block1Exp") and not(ShipType = "Block1PEZExp") and not AFTONLY {
        if FLflap:hasmodule("ModuleSEPControlSurface") {
            FLflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy", deploy).
        }
        FRflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy", deploy).
        ALflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy", deploy).
        ARflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy", deploy).

        FLflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy Angle", angleFwd).
        FRflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy Angle", angleFwd).
        ALflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy Angle", angleAft).
        ARflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy Angle", angleAft).

        FLflap:getmodule("ModuleSEPControlSurface"):SetField("Authority Limiter", authority).
        FRflap:getmodule("ModuleSEPControlSurface"):SetField("Authority Limiter", authority).
        ALflap:getmodule("ModuleSEPControlSurface"):SetField("Authority Limiter", authority).
        ARflap:getmodule("ModuleSEPControlSurface"):SetField("Authority Limiter", authority).
    }
    else if AFTONLY and not ShipType:contains("Exp") {
        ALflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy", deploy).
        ARflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy", deploy).

        ALflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy Angle", angleAft).
        ARflap:getmodule("ModuleSEPControlSurface"):SetField("Deploy Angle", angleAft).

        ALflap:getmodule("ModuleSEPControlSurface"):SetField("Authority Limiter", authority).
        ARflap:getmodule("ModuleSEPControlSurface"):SetField("Authority Limiter", authority).

    }
}




function FlapTrimUpdate {   // called every reentry guidance tick while above the flip
    if not FlapTrimArmed or not rsActive return.
    if ship:q*101.325 < FlapTrimQMin { set FlapTrimT0 to time:seconds. set FlapTrimSum to 0. set FlapTrimN to 0. return. }
    if FlapTrimT0 <= 0 set FlapTrimT0 to time:seconds.
    set FlapTrimSum to FlapTrimSum + rsU:x.
    set FlapTrimN to FlapTrimN + 1.
    if time:seconds < FlapTrimT0 + FlapTrimPeriod return.
    local trimU is FlapTrimSum/max(1, FlapTrimN).                       // [-] mean pitch input over the window
    set FlapTrimT0 to time:seconds.  set FlapTrimSum to 0.  set FlapTrimN to 0.
    if abs(trimU) < FlapTrimDead return.
    local trimEst is trimU*FlapLastAuth.                                 // [deg] flap deflection the steering holds on average
    local trimStep is round(min(FlapTrimStep, max(-FlapTrimStep, FlapTrimK*trimEst))).               // [deg] whole degrees
    set trimStep to min(FlapTrimMax - FlapTrim, max(-FlapTrimMax - FlapTrim, trimStep)).
    set trimStep to min(90 - FlapLastFwd, max(-FlapLastFwd, trimStep)).                               // keep both deploy angles in 0..90
    set trimStep to min(FlapLastAft, max(FlapLastAft - 90, trimStep)).
    if trimStep = 0 return.
    set FlapTrim to FlapTrim + trimStep.
    set FWDFlapDefault to FWDFlapDefault + trimStep.
    set AFTFlapDefault to AFTFlapDefault - trimStep.
    setflaps(FlapLastFwd + trimStep, FlapLastAft - trimStep, FlapLastDeploy, FlapLastAuth).
    reLogEv("Flap trim " + round(FlapTrim) + " deg (step " + trimStep + ", estimate " + round(trimEst, 1) + "): fwd " + round(FlapLastFwd, 1) + " / aft " + round(FlapLastAft, 1) + ", authority " + FlapLastAuth + ", mean pitch input " + round(trimU, 3) + " over " + FlapTrimPeriod + " s, q " + round(ship:q*101.325, 2) + " kPa, AoA " + round(vang(facing:forevector, velocity:surface), 1)).
}


function AutoDocking {
    if target:name:contains("Body") {
        set target to target:ship.
    }
    set textbox:style:bg to "starship_img/starship_main_square_bg".
    set target:loaddistance:orbit:unload to 25000.
    set target:loaddistance:orbit:load to 10050.
    set target:loaddistance:orbit:unpack to 2100.
    set target:loaddistance:orbit:pack to 2250.
    wait 0.001.
    if not (target:loaded) {
        wait 1.
        if not (target:loaded) {
            return.
        }
    }

    if ShipIsDocked {
        return.
    }
    else if target:dockingports[0]:haspartner {
        set TargetPicker:index to 0.
        set AutodockingIsRunning to false.
        ShowHomePage().
        set message1:text to "<b>Targets docking port is already occupied..</b>".
        set message2:text to "<b>Try again later..</b>".
        set message3:text to "".
        set message1:style:textcolor to yellow.
        set message2:style:textcolor to yellow.
        set message3:style:textcolor to yellow.
        wait 3.
        ClearInterfaceAndSteering().
        return.
    }

    set AutodockingIsRunning to true.
    InhibitButtons(1,1,0).
    HideEngineToggles(1).
    ShowButtons(0).
    set dockingmode to "None".
    set launchlabel:style:textcolor to grey.
    set landlabel:style:textcolor to grey.
    set ship:control:translation to v(0, 0, 0).
    set message1:style:textcolor to white.
    set message1:style:textcolor to white.
    set message1:style:textcolor to white.
    set maneuver3button:enabled to false.
    set ManeuverPicker:enabled to false.
    set TargetPicker:enabled to false.
    ShowHomePage().
    set steeringmanager:pitchtorquefactor to 0.75.
    set steeringmanager:yawtorquefactor to 0.75.
    set steeringmanager:rolltorquefactor to 0.75.
    sas off.
    set Continue to false.
    if KUniverse:activevessel = vessel(ship:name) {}
    else {
        set KUniverse:activevessel to vessel(ship:name).
    }
    if Tank:getmodule("ModuleSepPartSwitchAction"):getfield("current docking system") = "BTB" {
        Tank:getmodule("ModuleSepPartSwitchAction"):DoAction("next docking system", true).
    }
    Tank:getmodule("ModuleDockingNode"):SETFIELD("docking acquire force", 0).
    if ShipType = "Depot" {
        set steeringmanager:yawtorquefactor to 0.1.
    }

    set PortDistanceVector to target:position - ship:position.
    print "Initial Facing error: " + vang(target:facing:topvector, PortDistanceVector) + " degrees".
    //set VectorDraw to vecdraw(target:dockingports[0]:nodeposition, 5 * target:facing:topvector, magenta, "", 20, true, 0.005, true, true).

    if vang(target:facing:topvector, PortDistanceVector) < 120 {
        print "Maneuvring to Intermediate Safe Point..".
        set dockingmode to "INTMD".
        DetermineSafeVector().
        lock steering to AutoDockSteering().
        until SafeVector:mag < 25 or vang(target:facing:topvector, PortDistanceVector) > 120 or cancelconfirmed {
            BackGroundUpdate().
        }
    }
    if PortDistanceVector:mag > 250 {
        print "Approaching Docking Port..".
        set dockingmode to "APPR".
        lock steering to AutoDockSteering().
        until PortDistanceVector:mag < 75 or cancelconfirmed {
            BackGroundUpdate().
        }
    }
    if PortDistanceVector:mag < 250 {
        print "Docking to Docking Port..".
        set dockingmode to "DOCK".
        lock steering to AutoDockSteering().
    }

    until ship:dockingports[0]:state = "Docked (docker)" or ship:dockingports[0]:state = "Docked (dockee)" or ship:dockingports[0]:state = "Docked (same vessel)" or cancelconfirmed {
        BackGroundUpdate().
        set t to time:seconds.
    }
    until time:seconds > t + 0.5 or cancelconfirmed {
        BackGroundUpdate().
    }
    if not (cancelconfirmed) {
        HUDTEXT("Docking confirmed!", 5, 2, 20, green, false).
    }
    else if dockingmode = "DOCK" {
        unlock steering.
        wait 0.001.
        lock steering to lookdirup(facing:forevector, facing:topvector).
        until abs(RelVelX) < 0.05 and abs(RelVelY) < 0.05 and abs(RelVelZ) < 0.05 {
            rcs on.
            if hastarget {
                set RelativeVelocityVector to target:velocity:orbit - ship:velocity:orbit.
            }
            set RelVelX to vdot(facing:forevector, RelativeVelocityVector).
            set RelVelY to vdot(facing:starvector, RelativeVelocityVector).
            set RelVelZ to vdot(facing:topvector, RelativeVelocityVector).
            set ship:control:translation to v(3 * RelVelY, 3 * RelVelZ, 3 * RelVelX).
            set message1:text to "<b>Cancelling Velocity..</b>".
            set message2:text to "".
            set message3:text to "".
            BackGroundUpdate().
        }
    }
    set maneuver3button:enabled to true.
    set ManeuverPicker:enabled to true.
    set ManeuverPicker:index to 0.
    set TargetPicker:enabled to true.
    unlock steering.
    Droppriority().
    HideEngineToggles(0).
    ShowButtons(1).
    set ship:control:translation to v(0, 0, 0).
    set AutodockingIsRunning to false.
    SetInterfaceLocation().
    rcs off.
    ClearInterfaceAndSteering().
}


function AutoDockSteering {
    set runningprogram to "Auto-Docking".
    SendPing().
    rcs on.
    set textbox:style:bg to "starship_img/starship_main_square_bg".
    if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
    if not (cancelconfirmed) {
        set status1:style:textcolor to green.
        set message1:text to "<b><color=green>Auto-Docking in Progress..</color></b>  <size=13><color=yellow>(DON'T CHANGE VESSEL)</color></size>".
    }

    if not (hastarget) and not (ship:dockingports[0]:haspartner) or PortDistanceVector:mag > 10000 {
        set TargetPicker:index to 0.
        if PortDistanceVector:mag > 10000 {
            print "Target too far away (>10km)..".
            HUDTEXT("Target too far away (>10km)..", 10, 2, 20, red, false).
        }
        else {
            print "Target lost..".
            HUDTEXT("Target lost..", 10, 2, 20, red, false).
        }
        set cancelconfirmed to true.
        return lookdirup(facing:forevector, facing:topvector).
    }
    if ship:dockingports[0]:haspartner and t = 0 {
        set TargetPicker:index to 0.
        return lookdirup(facing:forevector, facing:topvector).
    }
    if KUniverse:activevessel = vessel(ship:name) {}
    else {
        set KUniverse:activevessel to vessel(ship:name).
        HUDTEXT("Auto-Docking Cancelled!", 10, 2, 20, red, false).
        HUDTEXT("Switching ships not allowed during Auto-Docking..", 10, 2, 20, red, false).
        set cancelconfirmed to true.
        return lookdirup(facing:forevector, facing:topvector).
    }

    wait 0.001.
    if hastarget {
        if target:name:contains("Docking Port") or target:name:contains("Body") {
            set PortDistanceVector to target:position - ship:dockingports[0]:nodeposition.
        }
        else {
            if target:distance < 2000 {
                set PortDistanceVector to target:dockingports[0]:nodeposition - ship:dockingports[0]:nodeposition.
                if not (target:dockingports[0]:nodetype = "QD") {
                    HUDTEXT("Target docking mode not set to 'QD-QD'..", 15, 2, 22, red, false).
                    HUDTEXT("Please select 'QD-QD' manually..", 15, 2, 20, yellow, false).
                    print "Target docking mode not set to QD-QD..".
                    print "Please select 'QD-QD' manually..".
                    set cancelconfirmed to true.
                    return lookdirup(facing:forevector, facing:topvector).
                }
                if abs((target:position - ship:position):mag - (target:dockingports[0]:nodeposition - ship:dockingports[0]:nodeposition):mag) > 37.5 * scale {
                    set PortDistanceVector to target:position - ship:position.
                    if dockingmode = "DOCK" {
                        HUDTEXT("Docking Node error detected..", 15, 2, 22, red, false).
                        HUDTEXT("Please dock manually..", 15, 2, 20, yellow, false).
                        print "Docking Node error detected..".
                        set cancelconfirmed to true.
                        return lookdirup(facing:forevector, facing:topvector).
                    }
                }
            }
            else {
                set PortDistanceVector to target:position - ship:position.
            }
        }
    }
    //set PVectorDraw to vecdraw(ship:position, PortDistanceVector, yellow, "", 20, true, 0.005, true, true).

    set RelDistX to vdot(facing:forevector, PortDistanceVector).
    set RelDistY to vdot(facing:starvector, PortDistanceVector).
    set RelDistZ to vdot(facing:topvector, PortDistanceVector).
    wait 0.001.
    if hastarget {
        set RelativeVelocityVector to target:velocity:orbit - ship:velocity:orbit.
    }
    set RelVelX to vdot(facing:forevector, RelativeVelocityVector).
    set RelVelY to vdot(facing:starvector, RelativeVelocityVector).
    set RelVelZ to vdot(facing:topvector, RelativeVelocityVector).

    wait 0.001.
    if hastarget {
        clearscreen.
        print "Target Name: " + target:name.
        print "Docking Mode: " + dockingmode.
        print " ".
        if target:distance < 2000 {
            print "Ship   State: " + ship:dockingports[0]:state.
            print "Target State: " + target:dockingports[0]:state.
            print "Target Node:  " + target:dockingports[0]:nodetype.
            print " ".
        }
        print "Distance X: " + round(RelDistX, 2).
        print "Distance Y: " + round(RelDistY, 2).
        print "Distance Z: " + round(RelDistZ, 2).
        print " ".
        print "Velocity X: " + round(RelVelX, 2).
        print "Velocity Y: " + round(RelVelY, 2).
        print "Velocity Z: " + round(RelVelZ, 2).
        print " ".
        print "Target Distance: " + round((target:position - ship:position):mag, 1).
        print "D-Port Distance: " + round(PortDistanceVector:mag, 1).
        print "Node Distance:   " + round((target:dockingports[0]:nodeposition - ship:dockingports[0]:nodeposition):mag, 1).
        print " ".
        print "Target Loaded:   " + target:loaded.
        print "Target Unpacked: " + target:unpacked.
        //print "cancelconfirmed: " + cancelconfirmed.
    }

    if dockingmode = "INTMD" {
        set message2:text to "<b>Target:</b>  Intermediate Safe Point  (" + round(SafeVector:mag, 1) + "m)".
        set message3:text to "<b>Relative Velocity (m/s):   </b><size=14>X: " + round(RelVelX, 2) + "   Y: " + round(RelVelY,2) + "   Z: " + round(RelVelZ,2) + "</size>".
        DetermineSafeVector().
        if vang(SafeVector, facing:forevector) < 5 and abs(RelVelY) < 0.5 and abs(RelVelZ) < 0.5 {
            set ship:control:translation to v(RelVelY/2, RelVelZ/2, (min(5, (SafeVector:mag - 20) / 10) + SafeVector:mag / 400) + RelVelX).
        }
        else if vang(SafeVector, facing:forevector) < 5 {
            set ship:control:translation to v(RelVelY, RelVelZ, 0).
        }
        else {
            set ship:control:translation to v(0, 0, 0).
        }
        //set SVectorDraw to vecdraw(ship:position, SafeVector, green, "", 20, true, 0.005, true, true).
        return lookdirup(SafeVector, facing:topvector).
    }
    if dockingmode = "APPR" {
        set message2:text to "<b>Target:</b>  Docking Port  (" + round(PortDistanceVector:mag, 1) + "m)".
        set message3:text to "<b>Relative Velocity (m/s):   </b><size=14>X: " + round(RelVelX, 2) + "   Y: " + round(RelVelY,2) + "   Z: " + round(RelVelZ,2) + "</size>".
        set PortApproachVector to target:position + 15 * target:facing:topvector + 20 * target:facing:forevector - ship:dockingports[0]:nodeposition.
        if vang(PortApproachVector, facing:forevector) < 5 and abs(RelVelY) < 0.15 and abs(RelVelZ) < 0.15 {
            set ship:control:translation to v(RelVelY/2, RelVelZ/2, (min(5, (PortDistanceVector:mag - 50) / 20) + PortDistanceVector:mag / 400) + RelVelX).
        }
        else {
            set ship:control:translation to v(RelVelY, RelVelZ, RelVelX).
        }
        return lookdirup(PortApproachVector, facing:topvector).
    }
    if dockingmode = "DOCK" {
        if not (cancelconfirmed) and hastarget {
            set message2:text to "<b>Target:</b>  Docking Port  (" + round(PortDistanceVector:mag, 1) + "m)".
            if PortDistanceVector:mag < 10 {
                set message3:text to "<b>Relative Distance (m):   </b><size=14>X: " + round(RelDistX, 2) + "   Y: " + round(RelDistY,2) + "   Z: " + round(RelDistZ,2) + "</size>".
            }
            else {
                set message3:text to "<b>Relative Velocity (m/s):   </b><size=14>X: " + round(RelVelX, 2) + "   Y: " + round(RelVelY,2) + "   Z: " + round(RelVelZ,2) + "</size>".
            }
            wait 0.001.
            if hastarget {
                if vang(target:facing:forevector, facing:forevector) < 5 and vang(facing:topvector, -target:facing:topvector) < 5 {
                    if RelDistZ > 7.5 {
                        set ship:control:translation to v(min(max(RelDistY, -6), 6) + 4 * RelVelY, min(max(RelDistZ, -2.25), 2.25) + 3 * RelVelZ, min(max(RelDistX, -6), 6) + 4 * RelVelX).
                    }
                    else {
                        set ship:control:translation to v(4 * (min(max(RelDistY, -0.75), 0.75) + RelVelY), min(max(RelDistZ, -0.75), 0.75) + 3 * RelVelZ, 4 * (min(max(RelDistX, -0.75), 0.75) + RelVelX)).
                    }
                }
                else {
                    set ship:control:translation to v(RelVelY, RelVelZ, RelVelX).
                }
                //set VectorDraw to vecdraw(target:dockingports[0]:nodeposition, -target:dockingports[0]:portfacing:vector, magenta, "", 20, true, 0.005, true, true).
                return lookdirup(target:facing:forevector, -target:dockingports[0]:portfacing:vector).
            }
            else {
                return lookdirup(facing:forevector, facing:topvector).
            }
        }
        else {
            return lookdirup(facing:forevector, facing:topvector).
        }
    }
}

function DetermineSafeVector {
    set SafeVector1 to target:position + 50 * Scale * target:facing:topvector + -25 * Scale * target:facing:forevector + 25 * Scale * target:facing:starvector - ship:position.
    set SafeVector2 to target:position + 50 * Scale * target:facing:topvector + -25 * Scale * target:facing:forevector - 25 * Scale * target:facing:starvector - ship:position.
    set SafeVector3 to target:position + 50 * Scale * target:facing:topvector + 25 * Scale * target:facing:forevector + 25 * Scale * target:facing:starvector - ship:position.
    set SafeVector4 to target:position + 50 * Scale * target:facing:topvector + 25 * Scale * target:facing:forevector - 25 * Scale * target:facing:starvector - ship:position.
    set SVlist to list(SafeVector1,SafeVector2,SafeVector3,SafeVector4).
    for vec in SVlist {
        set SV2list to SVlist:copy.
        SV2list:remove(SVlist:indexof(vec)).
        set SV3list to SV2list:copy.
        for vec2 in SV2list {
            if vec:mag < vec2:mag {
                SV3list:remove(SV3list:indexof(vec2)).
            }
        }
        if SV3list:length = 0 {
            set SafeVector to vec.
        }
    }
}















function LandwithoutAtmo {
    if addons:tr:hasimpact {
        set LandButtonIsRunning to true.
        set SteeringManager:ROLLCONTROLANGLERANGE to 10.
        set TimeToOVHD to 90.
        set config:ipu to max(CPUSPEED, 600).
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        set LandingFacingVector to v(0, 0, 0).
        set CosAngle to 1.
        set LandSomewhereElse to false.
        set LandingBurnStarted to false.
        set CancelVelocityHasStarted to false.
        set CancelVelocityHasFinished to false.
        set ApproachAltitude to 1.
        set NewTargetSet to false.
        SetPlanetData().
        LogToFile("Landing without Atmosphere Program Started").
        set runningprogram to "De-orbit & Landing".
        SetRadarAltitude().
        set message1:style:textcolor to white.
        set message2:style:textcolor to white.
        set message3:style:textcolor to white.
        set landlabel:style:textcolor to green.
        set launchlabel:style:textcolor to grey.
        HideEngineToggles(1).
        ShutDownAllEngines().
        set launchlabel:style:bg to "starship_img/starship_background".
        ShowButtons(0).
        InhibitButtons(1, 1, 0).
        for res in tank:resources {
            if res:name = "Oxidizer" {
                set RepositionOxidizer to TRANSFERALL("Oxidizer", Tank, HeaderTank).
                set RepositionOxidizer:ACTIVE to TRUE.
            }
            if res:name = "LiquidFuel" {
                set RepositionLF to TRANSFERALL("LiquidFuel", Tank, HeaderTank).
                set RepositionLF:ACTIVE to TRUE.
            }
            if res:name = "LqdMethane" {
                set RepositionLF to TRANSFERALL("LqdMethane", Tank, HeaderTank).
                set RepositionLF:ACTIVE to TRUE.
            }
        }
        sas off.
        rcs on.
        ActivateEngines(0).
        ActivateEngines(1).
        lock throttle to 0.
        if defined Nose {
            if ShipType:contains("Block1") and not ShipType:contains("EXP") {
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            }
            else {
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            }
        }
        Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
            sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        }

        if groundspeed > 50 or altitude > 10000 {
            LogToFile("Landing without atmo, with cancelling of velocity enabled").
            when horDist < horStopDist then {
                LogToFile("Cancelling velocity...").
                lock throttle to max(min(abs(LngLatErrorList[0]) / (CosAngle * 2000), min(29.43 / MaxAccel, CancelHorVelRatio * min(29.43, MaxAccel) / MaxAccel)), 0.33).
                set runningprogram to "Landing".
                set LandingFacingVector to vxcl(ApproachUPVector, ApproachVector).
                set CancelVelocityHasStarted to true.
                when LngLatErrorList[0] < 150 then {
                    lock throttle to 0.
                    if not SHipType:contains("SN") for engine in VACEngines {
                        engine:shutdown.
                    }
                    set CancelVelocityHasFinished to true.
                    when landingRatio > 1 then {
                        lock throttle to min(((DesiredDecel + Planet1G) * landingRatio) / MaxAccel, 2 * 9.81 / MaxAccel).
                        set LandingBurnStarted to true.
                        set LandingBurnDirection to vxcl(up:vector, velocity:surface).
                        LogToFile("Landing Burn Started").
                    }
                    LogToFile("LngError < 100m").
                }
            }
        }
        else {
            LogToFile("Landing without atmo, no cancelling of velocity").
            if kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
            }
            if not SHipType:contains("SN") for engine in VACEngines {
                engine:shutdown.
            }
            set LandingFacingVector to vxcl(ApproachUPVector, landingzone:position - ship:position):normalized.
            set runningprogram to "Landing".
            set CancelVelocityHasStarted to true.
            set CancelVelocityHasFinished to true.
            when landingRatio > 1 and groundspeed < 75 then {
                LogToFile("Landing Burn Started").
                lock throttle to min(((DesiredDecel + Planet1G) * landingRatio) / MaxAccel, 2 * 9.81 / MaxAccel).
                set LandingBurnStarted to true.
            }
        }
        lock STEERING to LandwithoutAtmoSteering().

        when verticalspeed > -10 and LandingBurnStarted then {
            GEAR on.
            set quickstatus3:pressed to true.
            LogToFile("Extending Landing Gear").
        }

        until verticalspeed > -0.02 and ship:status = "LANDED" and RadarAlt < 5 or verticalspeed > -0.02 and RadarAlt < 2 or ship:status = "LANDED" or cancelconfirmed and not ClosingIsRunning {
            if defined horStopDist {
                LandwithoutAtmoLabels().
                BackGroundUpdate().
                wait 0.001.
            }
        }

        lock steering to lookdirup(ship:up:vector,ship:facing:topvector).
        lock throttle to 0.
        wait 0.001.

        if cancelconfirmed and not ClosingIsRunning {
            ClearInterfaceAndSteering().
            return.
        }
        set runningprogram to "After Landing".
        if ShipType:contains("Block1") and not ShipType:contains("EXP") {HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).}
        else Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
        Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
        if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
            sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
            sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
        }
        set ship:control:translation to v(0, 0, 0).
        set ShutdownComplete to false.
        set ShutdownProcedureStart to time:seconds.
        LogToFile("Vehicle Touchdown, performing self-check").
        if GEAR {
            Tank:getmodule("ModuleLevelingBase"):doaction("auto-level", true).
        }
        if not LandSomewhereElse {
            set message1:text to "<b><color=green>Successful Landing Confirmed!</color></b> (" + round((SLEngines[0]:position - landingzone:position):mag - 0.5) + "m)".
        }
        else {
            set message1:text to "<b>Successful Landing Confirmed!</b> (" + round((SLEngines[0]:position - landingzone:position):mag) + "m)".
            set message1:style:textcolor to yellow.
        }
        set message2:text to "<b>Performing Vehicle Self-Check..</b>".
        set message2:style:textcolor to white.
        set message3:style:textcolor to white.

        ShutDownAllEngines().
        //set TwoVacEngineLanding to false.
        until ShutdownComplete {
            set message3:text to "<b>Please Standby..</b> (" + round((ShutdownProcedureStart + 17) - time:seconds) + "s)".
            BackGroundUpdate().
            if time:seconds > ShutdownProcedureStart + 17 {
                set ShutdownComplete to true.
            }
        }
        rcs off.
        set ship:control:neutralize to true.
        unlock steering.
        wait 0.001.
        lock throttle to 0.
        unlock throttle.
        set message1:text to "<b><color=green>Vehicle Self-Check OK!</color></b>".
        set message1:style:textcolor to white.
        set message2:text to "<b>Landing Program completed..</b>".
        set message3:text to "<b>Hatches may now be opened..</b>".
        set runningprogram to "None".
        if defined Nose {
            if ShipType:contains("Block1") and not ShipType:contains("EXP") {
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            }
            else {
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            }
        }
        Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
            sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        }
        unlock steering.
        LogToFile("Self-Check Complete, Landing Program Complete.").
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        wait 3.
        ClearInterfaceAndSteering().
    }
    else {
        ClearInterfaceAndSteering().
    }
}


function LandwithoutAtmoSteering {
    SendPing().
    set LngLatErrorList to LngLatError().
    set MaxAccel to max(ship:availablethrust / ship:mass, 0.000001).
    set BurnAccel to min(29.43, MaxAccel).
    set DesiredDecel to 4.
    set stopTime to airspeed / (DesiredDecel - Planet1G).
    set stopDist to 0.5 * airspeed * stopTime.
    set landingRatio to stopDist / RadarAlt.
    local lng to ship:geoposition:lng.
    local lat to ship:geoposition:lat.

    if (landingzone:lng - lng) < -180 {
        set LngDistanceToTarget to ((landingzone:lng - lng + 360) * Planet1Degree).
    }
    else {
        set LngDistanceToTarget to ((landingzone:lng - lng) * Planet1Degree).
    }
    local LatDistanceToTarget to max(landingzone:lat - lat, lat - landingzone:lat) * Planet1Degree.
    if LatDistanceToTarget < 0 {set LatDistanceToTarget to -1 * LatDistanceToTarget.}
    set DistanceToTarget to sqrt(LngDistanceToTarget * LngDistanceToTarget + LatDistanceToTarget * LatDistanceToTarget).

    if not (CancelVelocityHasStarted) {
        set CosAngle to cos(vang(velocityat(ship, time:seconds + TimeToOVHD):surface, vxcl(ApproachUPVector, velocityat(ship, time:seconds + TimeToOVHD):surface))).
    }
    set horDist to 1000 * DistanceToTarget.
    if horDist < stopDist + 10000 {
        set horDist to min(horDist, vdot(vxcl(up:vector, Landingzone:position - ship:position), ApproachVector)).
    }
    local horStopTime to groundspeed / BurnAccel.
    set horStopDist to (0.5 * BurnAccel * horStopTime * horStopTime) / CosAngle + 100.
    set CancelHorVelRatio to abs(horStopDist / horDist).

    if RadarAlt < 1000 and ErrorVector:MAG > (RadarAlt + 15) and groundspeed < 75 and not LandSomewhereElse {
        set LandSomewhereElse to true.
    }
    if LandingBurnStarted and verticalspeed > 0 {
        lock throttle to 0.
        set LandingBurnStarted to false.
    }

    if ErrorVector:mag > max(min(RadarAlt / 20, 10), 2.5) {
        set ErrorVector to ErrorVector:normalized * max(min(RadarAlt / 20, 10), 2.5).
    }

    if not (CancelVelocityHasStarted) {
        set SecondsToCancelHorVelocity to (horDist - horStopDist) / groundspeed.
        set x to SecondsToCancelHorVelocity + horStopTime.
        set OVHDlng to -9999.
        until OVHDlng > landingzone:lng {
            set OVHDlng to ship:body:geopositionof(positionat(ship, time:seconds + x)):lng - x / ship:body:rotationperiod * 360.
            set x to x + 1.
        }
        set TimeToOVHD to x.

        //set TimeToOVHD to SecondsToCancelHorVelocity + (velocityat(ship, time:seconds + SecondsToCancelHorVelocity + stopTime):surface:mag / BurnAccel) + (x / ship:body:rotationperiod * ship:orbit:period).

        //local LZPos to -angleaxis((((SecondsToCancelHorVelocity + horStopTime) / ship:orbit:period) / 360 * ship:orbit:period) / body:rotationperiod * 360, latlng(90,0):position - body:position) * (landingzone:position - body:position).
        //set TimeToOVHD to vang(ship:position - body:position, LZpos) / 360 * ship:orbit:period.

        set ApproachAltitude to ship:body:altitudeof(positionat(ship, time:seconds + TimeToOVHD)).
    }

    clearscreen.
    if CancelVelocityHasFinished {
        print "Radar Alt:      " + round(RadarAlt) + "m".
        print "stop time:      " + round(stopTime) + "s".
        print "stop dist:      " + round(stopDist) + "m".
        print "landing ratio:  " + round(landingRatio, 2).
    }
    else {
        print "Lng Error:      " + round(LngLatErrorList[0]) + "m".
        print " ".
        print "hor. distance:  " + round(horDist) + "m".
        print "hor. stop dist: " + round(horStopDist) + "m".
        print "groundspeed:    " + round(groundspeed) + "m/s".
        print "hor. stop time: " + round(horStopTime) + "s".
        print "cancel ratio:   " + round(CancelHorVelRatio, 2).
        print "T to cancel V:  " + round(SecondsToCancelHorVelocity) + "s".
        print " ".
        print "Time to OVHD:   " + round(TimeToOVHD) + "s".
        print "Radar Alt:      " + round(RadarAlt) + "m".
        print "LZ Altitude:    " + round(ApproachAltitude) + "m".
        print "Goal Alt:       " + round(landingzone:terrainheight + SafeAltOverLZ) + "m".
    }
    //print "Angle: " + vang(velocityat(ship, time:seconds + TimeToOVHD):surface, vxcl(ApproachUPVector, velocityat(ship, time:seconds + TimeToOVHD):surface)).
    //print "Cos Angle result: " + cos(vang(velocityat(ship, time:seconds + TimeToOVHD):surface, vxcl(ApproachUPVector, velocityat(ship, time:seconds + TimeToOVHD):surface))).

    if not CancelVelocityHasStarted and RadarAlt > SafeAltOverLZ + 1000 {
        if SecondsToCancelHorVelocity < 300 and not (RSS) or SecondsToCancelHorVelocity < 600 and RSS {
            if vang(facing:topvector, -up:vector) < 45 and vang(result, facing:forevector) < 10 {
                set ship:control:translation to v(LngLatErrorList[1] / 250, (ApproachAltitude - (landingzone:terrainheight + SafeAltOverLZ)) / 2500, 0).
            }
            else {
                set ship:control:translation to v(0, 0, 0).
            }
        }
    }
    else if CancelVelocityHasStarted {
        if addons:tr:hasimpact and not (ship:status = "LANDED") {
            rcs on.
            if vang(facing:topvector, -LandingFacingVector) < 10 and groundspeed < 25 and vang(facing:forevector, result) < 10 {
                set ship:control:translation to v(LngLatErrorList[1] / 10, LngLatErrorList[0] / 10, 0).
            }
            else {
                set ship:control:translation to v(0, 0, 0).
            }
        }
        if addons:tr:hasimpact and not (ship:status = "LANDED") and NewTargetSet {
            if abs(LngLatErrorList[0]) > 100 or abs(LngLatErrorList[1]) > 100 {
                set LandingFacingVector to vxcl(ApproachUPVector, landingzone:position - addons:tr:impactpos:position):normalized.
            }
        }
    }
    else {
        set ship:control:translation to v(0, 0, 0).
    }

    if RadarAlt > SafeAltOverLZ - 100 {
        set result to -velocity:surface:normalized.
    }
    else if not (LandSomewhereElse) and verticalspeed < -10 {
        set result to ship:up:vector - 0.15 * velocity:surface - 0.015 * ErrorVector.
    }
    else if not (LandSomewhereElse) and CancelVelocityHasFinished {
        set result to ship:up:vector.
    }
    else {
        set result to ship:up:vector - 0.025 * velocity:surface.
    }

    //set LdgVectorDraw to vecdraw(v(0, 0, 0), 5 * result:normalized, green, "Landing Vector", 20, true, 0.005, true, true).
    //set LdgFcgVectorDraw to vecdraw(v(0, 0, 0), -LandingFacingVector, blue, "Landing Vector", 20, true, 0.005, true, true).

    if CancelVelocityHasStarted and vang(facing:forevector, up:vector) < 45 {
        return lookDirUp(result, -LandingFacingVector).
    }
    else {
        return lookDirUp(result, -up:vector).
    }
}

function LandwithoutAtmoLabels {
    if CancelVelocityHasStarted {
        if RadarAlt > SafeAltOverLZ {
            set message1:text to "<b>Time to Landing Burn:</b>  " + timeSpanCalculator(ADDONS:TR:TIMETILLIMPACT).
        }
        else {
            set message1:text to "<b>Radar Altimeter:</b>                " + round(RadarAlt) + "m".
        }
    }
    else {
        set message1:text to "<b>Slowing down Ship in:</b>    " + timeSpanCalculator(SecondsToCancelHorVelocity).
        if STOCK {
            if (horDist - horStopDist) / groundspeed < 120 and kuniverse:timewarp:warp > 2 {
                set kuniverse:timewarp:warp to 2.
            }

            if (horDist - horStopDist) / groundspeed < 60 and kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
                rcs on.
                HUDTEXT("Stopping time-warp for burn..", 10, 2, 20, yellow, false).
            }
            if vang(facing:forevector, -velocity:surface) > 45 and kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
                HUDTEXT("Correcting to Retrograde..", 15, 2, 20, yellow, false).
            }
        }
        else {
            if (horDist - horStopDist) / groundspeed < 240 and kuniverse:timewarp:warp > 2 {
                set kuniverse:timewarp:warp to 2.
            }

            if (horDist - horStopDist) / groundspeed < 180 and kuniverse:timewarp:warp > 1 {
                set kuniverse:timewarp:warp to 1.
            }

            if (horDist - horStopDist) / groundspeed < 90 and kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
                rcs on.
                HUDTEXT("Stopping time-warp for burn..", 10, 2, 20, yellow, false).
            }
            if vang(facing:forevector, -velocity:surface) > 45 and kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
                HUDTEXT("Correcting to Retrograde..", 5, 2, 20, yellow, false).
            }
        }
        if abs(LngLatErrorList[1]) > 100 and kuniverse:timewarp:warp > 0 or abs(ApproachAltitude - (landingzone:terrainheight + SafeAltOverLZ)) > 1000 and kuniverse:timewarp:warp > 0 {
            if SecondsToCancelHorVelocity < 300 and not (RSS) or SecondsToCancelHorVelocity < 600 and RSS {
                set kuniverse:timewarp:warp to 0.
                HUDTEXT("Small RCS Corrections in progress..", 2.5, 2, 20, yellow, false).
            }
        }
    }

    if DistanceToTarget < 10 {
        set message2:text to "<b>Distance to Target:</b>           " + round(DistanceToTarget, 2) + "km".
    }
    else {
        set message2:text to "<b>Distance to Target:</b>           " + round(DistanceToTarget) + "km".
    }

    if addons:tr:hasimpact and not LandSomewhereElse {
        if CancelVelocityHasFinished {
            set message3:text to "<b>Track/X-Trk Error:</b>             " + round(LngLatErrorList[0]) + "m  " + round(LngLatErrorList[1]) + "m".
        }
        else if CancelVelocityHasStarted {
            set message3:text to "<b>Track/X-Trk Error:</b>             " + round(LngLatErrorList[0] / 1000, 2) + "km  " + round(LngLatErrorList[1] / 1000, 2) + "km".
        }
        else if abs(ApproachAltitude - landingzone:terrainheight - SafeAltOverLZ) > 1000 {
            set message3:text to "<b>R Alt. @LZ/X-Trk Error:</b>   <color=yellow>" + round((ApproachAltitude - landingzone:terrainheight) / 1000, 1) + "km</color>  " + round((LngLatErrorList[1] / 1000), 2) + "km".
        }
        else {
            set message3:text to "<b>R Alt. @LZ/X-Trk Error:</b>   " + round((ApproachAltitude - landingzone:terrainheight) / 1000, 1) + "km  " + round((LngLatErrorList[1] / 1000), 2) + "km".
        }
    }
    else {
        set message3:text to "<b><color=yellow>Landing off-Target..</color></b>".
    }
}.










//--------------Re-Entry & Landing Program----------------//



function ReEntryAndLand {
    if addons:tr:hasimpact {
        set rAlt to RadarAlt.
        SteeringManager:RESETTODEFAULT().
        set ProgramStartTime to time:seconds.
        if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") {set aoa to aoa.}
        if not ShipType:contains("Block1") set aoa to 62.
        set LandButtonIsRunning to true.
        if fullAuto or HideGUI g:hide().
        IgnitionChancesOpen:hide().
        set FindNewTarget to false.
        set LZsettoOLM to false.
        set tt to time:seconds + 20.
        set config:ipu to 2000.
        set LandSomewhereElse to false.
        set DistanceToTarget to 5000.
        SetPlanetData().
        set FlipAltitude to 700.
        set Bellyflop to false.
        set LandingFlipStart to time:seconds.
        set logAndUpdateTimer to time:seconds.
        for eng in SLEngines {
            if eng:hassuffix("activate") if eng:getmodule("ModuleSEPRaptor"):hasaction("disable actuate out") eng:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
        }
        set addons:tr:descentmodes to list(true, true, true, true).
        set addons:tr:descentgrades to list(false, false, false, false).
        LogToFile("Re-Entry & Landing Program Started").
        set runningprogram to "De-orbit & Landing".
        SetRadarAltitude().
        set message1:style:textcolor to white.
        set message2:style:textcolor to white.
        set message3:style:textcolor to white.
        set landlabel:style:textcolor to green.
        set launchlabel:style:textcolor to grey.
        HideEngineToggles(1).
        ShutDownAllEngines().
        set launchlabel:style:bg to "starship_img/starship_background".
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        set t to time:seconds.

        if ShipType:contains("Block1") and not ShipType:contains("EXP") {
            HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 25).
        }
        else if not (ShipType="Block1") {
            Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 25).
        }
        Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 25).
        if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
            sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 25).
            sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 25).
        }
        if Tank:hasmodule("ModuleSepPartSwitchAction") if Tank:getmodule("ModuleSepPartSwitchAction"):getfield("current docking system") = "QD" {
            Tank:getmodule("ModuleSepPartSwitchAction"):DoAction("next docking system", true).
        }
        for res in HeaderTank:resources {
            if not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") {
                set res:enabled to true.
            } 
        }
        
        for res in tank:resources {
            if res:name = "Oxidizer" {
                set RepositionOxidizer to TRANSFERALL("Oxidizer", Tank, HeaderTank).
                set RepositionOxidizer:ACTIVE to TRUE.
            }
            if res:name = "LiquidFuel" {
                set RepositionLF to TRANSFERALL("LiquidFuel", Tank, HeaderTank).
                set RepositionLF:ACTIVE to TRUE.
            }
            if res:name = "LqdMethane" {
                set RepositionLM to TRANSFERALL("LqdMethane", Tank, HeaderTank).
                set RepositionLM:ACTIVE to TRUE.
            }
        }

        ShowButtons(0).
        InhibitButtons(1, 1, 0).
        set currentAoA to round(vAng(facing:forevector, velocity:surface),1).
        if airspeed < 300 and currentAoA > 74 set Bellyflop to true.
        else set Bellyflop to false.
        when Bellyflop then {
            set FWDFlapDefault to 60/(Scale^0.2) + FlapTrim.     // keep the dynamic trim
            set AFTFlapDefault to 60*(Scale^0.2) - FlapTrim.
            setflaps(FWDFlapDefault, AFTFlapDefault, 1, 35).
        }
        if AFTONLY set AFTFlapDefault to 65.
        
        sas off.
        rcs off.
        //ActivateEngines(0).

        if ship:body:atm:sealevelpressure < 0.5 {
            setflaps(FWDFlapDefault - 20, AFTFlapDefault - 20, 1, 15).
            //ActivateEngines(1).
        }
        if ship:body:atm:sealevelpressure > 0.5 {
            setflaps(FWDFlapDefault, AFTFlapDefault, 1, 24).
        }

        if not AFTONLY FLflap:getmodule("ModuleSEPControlSurface"):DoAction("activate yaw control", true).
        if not AFTONLY FRflap:getmodule("ModuleSEPControlSurface"):DoAction("activate yaw control", true).
        if not AFTONLY ALflap:getmodule("ModuleSEPControlSurface"):DoAction("deactivate yaw control", true).
        if not AFTONLY ARflap:getmodule("ModuleSEPControlSurface"):DoAction("deactivate yaw control", true).


        
        if DynamicBanking {
            set timesChecked to 0.
            when alt:radar < 64000 * Scale then {
                set timesChecked to timesChecked + 1.
                //hudtext("Searching Tower..",3,2,16,yellow,true).
                set TargetedOLM to "False".
                for x in shiplist {
                    if x:name:contains("OrbitalLaunchMount") and not x:name:contains("Debris") set TargetedOLM to x:name.
                }
                if TargetedOLM:contains("OrbitalLaunchMount") set OLMFound to true.
                else set OLMFound to false.
                if OLMFound when alt:radar < 58000 * Scale then if OLMFound {
                    //hudtext("Loading Tower..",3,2,16,yellow,true).
                    set Vessel(TargetedOLM):loaddistance:landed:load to DistanceToTarget*1250+alt:radar.
                    set Vessel(TargetedOLM):loaddistance:prelaunch:load to DistanceToTarget*1250+alt:radar.
                    set Vessel(TargetedOLM):loaddistance:landed:unpack to DistanceToTarget*1200+alt:radar.
                    set Vessel(TargetedOLM):loaddistance:prelaunch:unpack to DistanceToTarget*1200+alt:radar.
                    when Vessel(TargetedOLM):loaded then {
                        if Vessel(TargetedOLM):partsnamed("OLM.B2"):length > 0 or Vessel(TargetedOLM):partstitled("Starship Orbital Launch Mount 2"):length > 0 set PadB to true.
                        if Vessel(TargetedOLM):PARTSNAMED("SLE.SS.OLIT.MZ"):length > 0 and Vessel(TargetedOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base"):length > 0  
                            set TowerHeadingVector to vxcl(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Vessel(TargetedOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
                        else if Vessel(TargetedOLM):PARTSNAMED("PadB.Chopsticks"):length > 0 and Vessel(TargetedOLM):PARTSTITLED("Starship Orbital Launch Tower 2"):length > 0  
                            set TowerHeadingVector to vxcl(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Vessel(TargetedOLM):PARTSTITLED("Starship Orbital Launch Tower 2")[0]:position).
                        else {
                            set TowerHeadingVector to vCrs(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):north:vector).
                            set LandSomewhereElse to true.
                            hudtext("Tower is missing some parts !!! Landing somewhere else",10,2,18,red,true).
                        }
                        local upT0 is (TgtLandingzone:position - body:position):normalized.
                        local nT0  is vxcl(upT0, latlng(90,0):position - TgtLandingzone:position):normalized.
                        set reApprHdg to arctan2(vdot(TowerHeadingVector, vcrs(upT0, nT0)), vdot(TowerHeadingVector, nT0)).
                        if (Vessel(TargetedOLM):partstitled("Starship Orbital Launch Mount"):length > 0 or Vessel(TargetedOLM):partstitled("Starship Orbital Launch Mount 2"):length > 0) and (landingzone:position - Vessel(TargetedOLM):position):mag < 5000 {
                            hudtext("Landingzone set on OLM",10,2,18,green,true).
                            if RSS {
                                set landingzone to latlng(round(body:geopositionof(Vessel(TargetedOLM):position):lat, 7), round(body:geopositionof(Vessel(TargetedOLM):position):lng, 7)).
                            }
                            else {
                                set landingzone to latlng(round(body:geopositionof(Vessel(TargetedOLM):position):lat, 5), round(body:geopositionof(Vessel(TargetedOLM):position):lng, 5)).
                            }
                        }
                        set TgtLandingzone to landingzone.
                        if vAng(TowerHeadingVector, vCrs(Vessel(TargetedOLM):up:vector,vxcl(Vessel(TargetedOLM):up:vector,velocity:surface))) > 90 set bank to -1.
                        else set bank to 1.
                        //set TowerHeadDraw to vecDraw(HeaderTank:position,TowerHeadingVector,red,"Tower",2,true,0.2).
                        if vAng(TowerHeadingVector, Vessel(TargetedOLM):north:vector) < 23 set TowerHeading to "North".
                        else if vAng(TowerHeadingVector, Vessel(TargetedOLM):north:vector + vCrs(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):north:vector)) < 23 set TowerHeading to "North-East".
                        else if vAng(TowerHeadingVector, Vessel(TargetedOLM):north:vector - vCrs(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):north:vector)) < 23 set TowerHeading to "North-West".
                        else if vAng(TowerHeadingVector, -Vessel(TargetedOLM):north:vector) < 23 set TowerHeading to "South".
                        else if vAng(TowerHeadingVector, -Vessel(TargetedOLM):north:vector + vCrs(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):north:vector)) < 23 set TowerHeading to "South-East".
                        else if vAng(TowerHeadingVector, -Vessel(TargetedOLM):north:vector - vCrs(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):north:vector)) < 23 set TowerHeading to "South-West".
                        else if vAng(TowerHeadingVector, vCrs(Vessel(TargetedOLM):up:vector, Vessel(TargetedOLM):north:vector)) < 23 set TowerHeading to "East".
                        else set TowerHeading to "West".
                        set dbactive to true.
                        set Vessel(TargetedOLM):loaddistance:landed:unpack to 2200.
                        wait 0.
                        set Vessel(TargetedOLM):loaddistance:landed:pack to 3250.
                        wait 0.001.
                        set Vessel(TargetedOLM):loaddistance:prelaunch:unpack to 2200.
                        wait 0.
                        set Vessel(TargetedOLM):loaddistance:prelaunch:pack to 3250.
                        wait 0.001.
                        set Vessel(TargetedOLM):loaddistance:landed:load to 3200.
                        wait 0.
                        set Vessel(TargetedOLM):loaddistance:landed:unload to 4250.
                        wait 0.001.
                        set Vessel(TargetedOLM):loaddistance:prelaunch:load to 3200.
                        wait 0.
                        set Vessel(TargetedOLM):loaddistance:prelaunch:unload to 4250.
                        wait 0.001.
                        //hudtext("Unloading Tower.",3,2,16,green,true).
                    }
                }
                else hudtext("No Tower Found..",3,2,16,red,true).
            }
        }

        if LFShip > max(FuelVentCutOffValue, MaxFuel) and ship:body:atm:sealevelpressure > 0.5 and not ShipType:contains("SN") {
            ToggleHeaderTank(0).
            sCMNTank:activate.
            when LFShip < max(FuelVentCutOffValue, MaxFuel) then {
                sCMNTank:shutdown.
                ToggleHeaderTank(1).
            }
        }

        LngLatError().

        when alt:radar < ship:body:atm:height * 1.01 then {
            set ReentryVector to ReEntrySteering().
            ReRawSteerInit().
            when true then { if rsActive ReRawSteer(result). return rsActive. }
        }



        when altitude < body:atm:height then {
            //set quickstatus1:pressed to true.
            //LogToFile("<Atmosphere Height, Body-Flaps Activated").
            when airspeed < 2150 or airspeed < 7100 and RSS then {
                set t to time:seconds.
                if ship:body:atm:sealevelpressure < 0.5 {
                    setflaps(FWDFlapDefault - 20, AFTFlapDefault - 20, 1, 16).
                }
                else {
                    setflaps(FWDFlapDefault, AFTFlapDefault, 1, 32).
                }
                set FlapTrimArmed to true.
                set FlapTrimT0 to 0.  set FlapTrimSum to 0.  set FlapTrimN to 0.
                when airspeed < 1000*Scale then {
                    set PlotAoA to (currentAoA + PlotAoA + aoa)/3.
                }
                when airspeed < reVAoASw and (reFinal or reTerm or not (DynamicBanking and dbactive)) then {
                    set aoa to LandingAoA.
                    set DescentAngles to list(aoa, aoa, aoa, aoa).
                    set PlotAoA to (PlotAoA + LandingAoA)/2.
                }

                when airspeed < 310 and ship:body:atm:sealevelpressure > 0.5 or airspeed < 750 and ship:body:atm:sealevelpressure < 0.5 and KSRSS or airspeed < 2000 and ship:body:atm:sealevelpressure < 0.5 and RSS or airspeed < 450 and ship:body:atm:sealevelpressure < 0.5 and STOCK then {
                    set reAoARetMax to 70.
                    set t to time:seconds.
                    if ship:body:atm:sealevelpressure > 0.5 {
                        setflaps(FWDFlapDefault, AFTFlapDefault, 1, 35).                        
                    }
                    else {
                        setflaps(FWDFlapDefault - 20, AFTFlapDefault - 20, 1, 24).
                    }
                    set runningprogram to "Final Approach".
                    wait 0.1.
                    set below300Time to time:seconds.
                    if not DynamicBanking when time:seconds > below300Time + 1.2 then CheckLZReachable().
                    else when RadarAlt < 6000 * Scale then CheckLZReachable().
                    LogToFile("Vehicle is Subsonic, precise steering activated").
                    when RadarAlt < 7200 then {
                        //InhibitButtons(1, 1, 1).
                        LandAtOLM().
                        wait 0.
                        if not (TargetOLM = "False") and not LandSomewhereElse when Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded then {
                            lock PositionError to vxcl(up:vector, Nose:position - landingzone:position).
                            if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 or Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2"):length > 0 set PadB to true.
                            set Vessel(TargetOLM):loaddistance:landed:unpack to 1500.
                            set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 1500.
                            when Vessel(TargetOLM):distance < 1300 then {
                                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + 1*Scale + ", 2")).
                                if PadB sendMessage(Vessel(TargetOLM), "MechazillaArms,9.8,10,90,true").
                                else sendMessage(Vessel(TargetOLM), "MechazillaArms,8.5,10,90,true").
                                sendMessage(Vessel(TargetOLM), "ExtendMechazillaRails").
                            }
                        }
                        if ship:body:atm:sealevelpressure > 0.5 {
                            when RadarAlt < 1800 then {
                                if LFShip > 0.8*FuelVentCutOffValue and ship:body:atm:sealevelpressure > 0.5 {
                                    sCMNTank:activate.
                                    when LFShip < 0.75*FuelVentCutOffValue then {
                                        sCMNTank:shutdown.
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        when RadarAlt < FlipAltitude + abs(verticalSpeed*2) then {
            set slActuateTxt to "".
            if SLEngines[2]:hassuffix("activate") { 
                SLEngines[2]:activate.
                slActuateCoM(SLEngines[2]).
            }
            when RadarAlt < FlipAltitude + abs(verticalSpeed*1.2) then if SLEngines[1]:hassuffix("activate") {
                SLEngines[1]:activate.
                slActuateCoM(SLEngines[1]).
            }
            when RadarAlt < FlipAltitude + abs(verticalSpeed*0.7) then if SLEngines[0]:hassuffix("activate") {
                SLEngines[0]:activate.
                slActuateCoM(SLEngines[0]).
            }
            if ship:body:atm:sealevelpressure < 0.5 ActivateEngines(1).
        }
        
        if ship:body:atm:sealevelpressure > 0.5 {
            until RadarAlt < FlipAltitude or altitude - AvailableLandingSpots[4] < FlipAltitude or cancelconfirmed and not ClosingIsRunning or vAng(facing:forevector,up:vector) < 45 and RadarAlt < 2*FlipAltitude {
                ReEntryData().
                if time:seconds > TimeSinceLastSteering + 0.2 and alt:radar < ship:body:atm:height * 1.1 set ReentryVector to ReEntrySteering().
                wait 0.02.
            }
            LogToFile("Radar Altimeter < " + round(FlipAltitude) + " (" + round(RadarAlt) + "), starting Landing Procedure").
        }
        if ship:body:atm:sealevelpressure < 0.5 {
            wait 0.001.
            if (0.8 * max(SLEngines[0]:availablethrust, 0.000001) * 3) / ship:mass > 2 * 9.805 {
                if not SHipType:contains("SN") for eng in VACEngines {
                    eng:shutdown.
                }
            }

            function CalcCancelTime {
                local ISP to EngineISP.
                local F to 0.8 * ship:availablethrust.
                local v0 to groundspeed.
                local m0 to ship:mass.
                local g0 to 9.805.

                // Calculate the exhaust velocity
                local ve to ISP * g0.

                // Calculate the mass flow rate
                local dm to F / ve.

                // Calculate the burn time to bring the rocket to a full stop
                local CancelTime to (v0 * m0) / F.

                // Number of intervals for the numerical integration
                local num_intervals to 10.

                // Calculate the step size for the integration
                local h to CancelTime / num_intervals.

                // Initialize the sum for the integration
                local Cdistance to 0.

                // Initialize the previous velocity
                local current_velocity to v0.

                // Perform the numerical integration using the trapezoidal rule
                for i in range(0, num_intervals) {
                    local t to i * h.
                    local mt to m0 - dm * t.
                    local acceleration to F / mt.
                    local new_velocity to current_velocity - acceleration * h.
                    set Cdistance to Cdistance + (current_velocity + new_velocity) * h / 2.
                    set current_velocity to new_velocity.
                }

                return Cdistance.
            }



            lock CancelDist to CalcCancelTime().
            lock Dist2LandProc to vxcl(up:vector, ship:position - landingzone:position):mag - CancelDist - 600 - 3 * groundspeed.

            until vxcl(up:vector, ship:position - landingzone:position):mag < CancelDist + 500 + 3 * groundspeed or cancelconfirmed and not ClosingIsRunning {
                ReEntryData().
                if time:seconds > TimeSinceLastSteering + 0.2 and alt:radar < ship:body:atm:height * 1.1 set ReentryVector to ReEntrySteering().
                wait 0.02.
            }

            LogToFile("Starting Low Atmo Landing Procedure").
        }
        if cancelconfirmed {
            sas on.
            ClearInterfaceAndSteering().
        }
        
    
//------------------Re-Entry Loop-----------------------///



function ReEntrySteering {
    if not SteeringIsRunning {
        set rAlt to RadarAlt.
        set SteeringIsRunning to true.
        if aoa:typename = "String" {set aoa to (aoa):toscalar.}
        local rcsErr is 0.
        if result:typename = "Direction" set rcsErr to vang(facing:forevector, result:forevector).
        if ship:q < rsQRcs and not reTerm or rcsErr > 8 and not reTerm {
            rcs on.
        }
        else if rcsErr < 3 and angularVel:mag < 0.02 {
            rcs off.
        }
        set currentAoA to round(vAng(facing:forevector, velocity:surface),1).

        if rAlt > FlipAltitude + 100 {
            lock throttle to 0.
        }

        if time:seconds > reLLETime + 0.8 {
            set LngLatErrorList to LngLatError().
            set reLLETime to time:seconds.
        }
        ReGuidUpdate().
        if rAlt > FlipAltitude + 100 FlapTrimUpdate().

        if airspeed < 320 and currentAoA > 74 and time:seconds - ProgramStartTime > 2 set Bellyflop to true.
        if Bellyflop set minAoA to 70.
        else set minAoA to 42.

        // --- guidance outputs ---
        if reGActive or reTerm {
            set yawctrl to round(reYawCmd, 1).
            set DesiredAoA to reAoACmd.
        }
        else {  
            set yawctrl to 0.
            set DesiredAoA to aoa.
        }
        set maxAoA to 90 - (90 - reAoARetMax)*sin(min(abs(yawctrl), rePhiMaxH))/sin(rePhiMaxH).
        if reTerm set maxAoA to reAoAMaxT.                                      // bellyflop: the bank/AoA limit is a path-mode limit (with yaw 35-41 it pinned the AoA to 74-76 and made it follow the yaw)
        set DesiredAoA to min(max(minAoA, DesiredAoA), maxAoA).
        set pitchctrl to DesiredAoA - aoa. 

        local vSt is velocity:surface.
        if reTerm set vSt to vSt + (reAeroV - up:vector*(body:mu/body:position:sqrmagnitude))*reSteerLead.   // [m/s] predicted velocity
        if reTerm and reE1Term:mag > 0.5 {
            if reFrameT0 < 0 set reFrameT0 to time:seconds.
            local fw is min(1, (time:seconds - reFrameT0)/reFrameBlend).
            set SRFPRGD to lookdirup(vSt, vxcl(vSt, up:vector + reE1Term*fw)).
        }
        else {
            if reTerm set SRFPRGD to lookdirup(vSt, srfprograde:topvector).
            else set SRFPRGD to srfprograde.
            set reFrameT0 to -1.
        }

        set GuidVec to SRFPRGD * R(-DesiredAoA , 0, 0).
        set GuidVec to angleaxis(yawctrl, srfprograde:vector) * GuidVec.
        
        set yawOffset to vAng(vxcl(facing:topvector, GuidVec:vector),facing:forevector).
        if currentAoA > 77 set yawIncrease to min((max((yawOffset - 0.2) / 2, 0.05))^1.4, 1).
        else set yawIncrease to 0.

        if rsActive {
            set resultVec to GuidVec:vector:normalized + vxcl(up:vector, vxcl(facing:forevector, GuidVec:vector:normalized))*yawIncrease.
        }
        else {
            //SteeringCompensation
            set steeringOffset to vAng(vxcl(facing:starvector, GuidVec:vector),facing:forevector).
            set steeringDamp to min((max((steeringOffset - 0.2) / 4, 0.05))^1.4, 1).
            set stabalizeDamp to min((max((0.25/max(0.1,steeringOffset)), 0.8))^1.2, 5).
    
            if abs(yawctrl) > 8 {
                if currentAoA > 89 set stableDamp to -(currentAoA-89)/40.
                else if currentAoA < 55 {set stableDamp to (55-currentAoA)/40.}
                else set stableDamp to 0.
            } else {
                if currentAoA > 80 set stableDamp to -(currentAoA-80)/40.
                else if currentAoA < 50 {set stableDamp to (50-currentAoA)/40.}
                else set stableDamp to 0.
            }
            set resultVec to GuidVec:vector:normalized + vxcl(up:vector, vxcl(facing:forevector, GuidVec:vector:normalized))*yawIncrease + facing:forevector:normalized * steeringDamp * stabalizeDamp + facing:topvector * stableDamp.
        }

        if Bellyflop and reTerm set ReentryRoll to -vxcl(resultVec, SRFPRGD:vector:normalized) * angleAxis(reRollCmd, resultVec) + (resultVec:normalized - facing:forevector).
        else if Bellyflop set ReentryRoll to -vxcl(resultVec, SRFPRGD:vector:normalized) * angleAxis(min(max(-5,1.4*yawctrl),5), resultVec) + (resultVec:normalized - facing:forevector).
        else set ReentryRoll to -vxcl(resultVec, SRFPRGD:vector:normalized) + (resultVec:normalized - facing:forevector).

        local stDt is max(0.01, time:seconds - TimeSinceLastSteering).
        if not (defined reResF) { set reResF to resultVec:normalized. set reRollF to ReentryRoll:normalized. }
        local stK is min(1, stDt/reSteerTau).
        set reResF  to (reResF  + (resultVec:normalized   - reResF) *stK):normalized.
        set reRollF to (reRollF + (ReentryRoll:normalized - reRollF)*stK):normalized.
        set result to lookdirup(reResF, reRollF).
        set steeringOffsetFinal to vang(result:forevector, facing:forevector).

        clearscreen.
        print "Mode: " + reMode + "   side " + reSigP + "   trig " + reTrig + "   plan #" + reNPlan.
        print "IPU left: " + OPCODESLEFT  + "/" + config:ipu + "   sim steps/plan: " + reSimNP + "   loop " + round(reDtG,2) + " s".
        print "AoA des/now: " + round(DesiredAoA,1) + " / " + round(currentAoA,1) + "   Bank: " + round(yawctrl,1) + "  (eff " + round(reDbgPhiM) + ", kPhi " + round(reKPhi,2) + ")".
        print "Aim heading " + round(rePsiH,1) + " deg, turn start " + round(reY1/1000,1) + " km from the line" + "   turn capacity " + round(reKT,2) + " rad/lnV".
        print "Pred. turn start V/heading: " + round(reVS) + " m/s / " + round(rePsiS,1) + " deg   roll-out: " + round(-reXR/1000,1) + " km, " + round(reVR) + " m/s, lat " + round(reYEnd/1000,2) + " km".
        print "Range: pred handover " + round(reRangeErr/1000,1) + " km past P2   (" + round(reSlA/1000,1) + " km/deg)   converged " + reNConvN.
        print "Turn bank plan/now/max: " + round(reSimPhi) + " / " + round(rePhFB) + " / " + round(reEqPhi) + "   capacity short: " + reCapShort + "   turn-now max " + round(reDPsiMax,1) + " deg".
        print "Final line rotation: " + round(reRelax,1) + " deg of " + round(max(0, reRot),1) + " (start " + round((1 - reKHdg)*max(0, reRot),1) + ")   P1 " + round((-reXH + reD1Gap)/1000,1) + " km, P2 " + round(-reXH/1000,1) + " km before the target".
        print "TURN start x/turn/V: " + round(-reTurnLog[0]/1000,1) + " km / " + round(reTurnLog[1],1) + " deg / " + round(reTurnLog[2]) + " m/s".
        print "Roll-out   x/lat/V:  " + round(-reRollLog[0]/1000,1) + " km / " + round(reRollLog[1]/1000,2) + " km / " + round(reRollLog[2]) + " m/s".
        print "SteeringOffset: " + round(steeringOffsetFinal,1) + "   Bellyflop: " + Bellyflop.
        print " ".
        if DynamicBanking and DBactive print "Tower Rotation: " + TowerHeading.

        if ship:body:atm:sealevelpressure < 0.5 {
            print " ".
            print "Mass: " + round(ship:mass).
            print "CancelTime: " + round(CancelTime).
            print "CancelDist: " + round(CancelDist).
            print "Dist: " + round(vxcl(up:vector, ship:position - landingzone:position):mag).
            print "Dist2LandProc: " + round(Dist2LandProc).
        }

        set TimeSinceLastSteering to time:seconds.
        set SteeringIsRunning to false.
        return result.
    }
    else {
        return result.
    }
}



function ReEntryData {
    if time:seconds > logAndUpdateTimer + 3 {
        BackGroundUpdate().
        LogToFile("Re-Entry Telemetry").
        set logAndUpdateTimer to time:seconds.
    }

    if airspeed < 450 and kuniverse:timewarp:warp > 1 {set kuniverse:timewarp:warp to 1.}
    if rAlt < 1500 and kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
    if ship:body:atm:sealevelpressure < 0.5 {
        if vxcl(up:vector, ship:position - landingzone:position):mag < CancelDist + 10000 and kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
    }

    if airspeed > 300 {
        set runningprogram to "De-orbit & Landing".
        set status1:style:textcolor to green.
    }
    else if rAlt > 8000 {
        set runningprogram to "Final Approach".
        set status1:style:textcolor to green.
    }
    else {
        set runningprogram to "Landing".
        set status1:style:textcolor to green.
        if time:seconds > tLZ + 10 {
            if RSS {
                set ship:control:translation to v(LngLatErrorList[1] / 15, 0, -LngLatErrorList[0] / 100).
            }
            else {
                set ship:control:translation to v(LngLatErrorList[1] / 30, 0, -LngLatErrorList[0] / 25).
            }
        }
    }

    //if hastarget and not (LZsettoOLM) and not (NewTargetSet) {
    //    if target:name:contains("OrbitalLaunchMount") {
    //        set landingzone to target:geoposition.
    //        LandAtOLM().
    //        set NewTargetSet to true.
    //    }
    //}

    if result = V(0,0,0) {
        set result to lookdirup(facing:forevector, facing:topvector).
    }
    if time:seconds > tt + 4 and not AFTONLY {
        if altitude < 45000*Scale and not KSRSS or altitude < 55000 and KSRSS {
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 9).
            else 
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 9).
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 9).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 9).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 9).
            }
        }
        else {
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 3).
            else 
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 3).
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 2).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 3).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 2).
            }
        }
        set tt to time:seconds.
    }
    else if time:seconds > tt + 4 {
        if altitude < 45000*Scale and not KSRSS or altitude < 55000 and KSRSS {
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
            else
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 24).
            }
        }
        else {
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 6).
            else
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 6).
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 4).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 5).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 5).
            }
        }
        set tt to time:seconds.
    }

    set LngDistanceToTarget to 0.
    SetPlanetData().
    if (TgtLandingzone:lng - ship:geoposition:lng) < -180 {
        set LngDistanceToTarget to ((TgtLandingzone:lng - ship:geoposition:lng + 360) * Planet1Degree).
    }
    else {
        set LngDistanceToTarget to ((TgtLandingzone:lng - ship:geoposition:lng) * Planet1Degree).
    }
    set LatDistanceToTarget to max(TgtLandingzone:lat - ship:geoposition:lat, ship:geoposition:lat - TgtLandingzone:lat) * Planet1Degree.
    if LatDistanceToTarget < 0 {set LatDistanceToTarget to -1 * LatDistanceToTarget.}
    //print(LngDistanceToTarget).
    set DistanceToTarget to sqrt(LngDistanceToTarget * LngDistanceToTarget + LatDistanceToTarget * LatDistanceToTarget).

    if not ClosingIsRunning {
        if FindNewTarget and addons:tr:hasimpact {
            if Slope < 2.5 {
                set message1:text to "<b>Time to Landing Burn:</b>  " + timeSpanCalculator(ADDONS:TR:TIMETILLIMPACT) + "     <color=green><b>Slope:  </b>" + round(Slope, 1) + "°</color>".
            }
            else if Slope > 2.5 and Slope < 5 {
                set message1:text to "<b>Time to Landing Burn:</b>  " + timeSpanCalculator(ADDONS:TR:TIMETILLIMPACT) + "     <color=yellow><b>Slope:  </b>" + round(Slope, 1) + "°</color>".
            }
            else {
                set message1:text to "<b>Time to Landing Burn:</b>  " + timeSpanCalculator(ADDONS:TR:TIMETILLIMPACT) + "     <color=red><b>Slope:  </b>" + round(Slope, 1) + "°</color>".
            }
        }
        else if addons:tr:hasimpact {
            if ADDONS:TR:TIMETILLIMPACT > 15 {
                set message1:text to "<b>Time to Landing Burn:</b>  " + timeSpanCalculator(ADDONS:TR:TIMETILLIMPACT).
            }
            else {
                set message1:text to "<b>Radar / Flip Altitude:</b>        " + round(RadarAlt) + "m / " + round(FlipAltitude) + "m".
            }
        }

        if DistanceToTarget < 10 {
            set message2:text to "<b>Distance to Target:</b>           " + round(DistanceToTarget, 2) + "km".
        }
        else {
            if ship:body:atm:sealevelpressure > 0.5 {
                set message2:text to "<b>Distance to Target:</b>           " + round(DistanceToTarget) + "km".
            }
            else {
                set message2:text to "<b>Distance to Target:</b>           " + round(DistanceToTarget) + "km <color=grey>/ " + round(Dist2LandProc / 1000) + "km</color>".
            }
        }

        if abs(LngLatErrorList[0]) < 100 and abs(LngLatErrorList[1]) < 100 and RadarAlt < 10000 and ship:body:atm:sealevelpressure > 0.5 {
            set message3:text to "<b>Track/X-Trk Error:</b>             " + round(LngLatErrorList[0]) + "m  " + round(LngLatErrorList[1]) + "m".
        }
        else if vang(ApproachVector, velocity:surface) < 90 {
            set message3:text to "<b>Track/X-Trk Error:</b>             " + round(LngLatErrorList[0] / 1000, 2) + "km  " + round((LngLatErrorList[1] / 1000), 2) + "km".
        }
        else {
            set message3:text to "<b>Track Error:          </b>             " + round(LngLatErrorList[0] / 1000, 2) + "km".
        }
    }

    if rAlt < 15000 and not ClosingIsRunning {
        if altitude < rAlt {
            SetRadarAltitude().
        }
        if ship:body:atm:sealevelpressure > 0.5 {
            if abs(LngLatErrorList[0]) > 5000 * Scale or abs(LngLatErrorList[1]) > 25 * Scale {
                set message3:style:textcolor to yellow.
            }
            else {
                set message3:style:textcolor to white.
            }
        }
        if ship:body:atm:sealevelpressure < 0.5 {
            if abs(LngLatErrorList[0]) > 7500 * Scale or abs(LngLatErrorList[1]) > 150 {
                set message3:style:textcolor to yellow.
            }
            else {
                set message3:style:textcolor to white.
            }
        }
    }
    if rAlt < 2500 {
        if abs(LngLatErrorList[0]) > 10 and ship:body:atm:sealevelpressure > 0.5 or abs(LngLatErrorList[1]) > 5 or abs(LngLatErrorList[0]) > 500 and ship:body:atm:sealevelpressure < 0.5 {
            if not ClosingIsRunning {
                set message3:style:textcolor to yellow.
            }
        }
        else {set message3:style:textcolor to white.}
    }
}

function rsWRef {
    parameter e, wMax, ts, ab.
    local s is 1. if e < 0 set s to -1.
    return s*min(wMax, min(sqrt(2*ab*abs(e)), abs(e)/ts)).
}

function ReRawSteer {
    parameter tgt.
    local now is time:seconds.
    local dt is now - rsLastT.
    if dt < rsPeriod return.
    set rsLastT to now.

    // --- measured body rates [deg/s] from the change of facing ---
    local rawFw is facing:forevector.
    local rawTp is facing:topvector.
    local rawSt is facing:starvector.
    local rawW is v(vdot(rawFw - rsLastF, rawTp), vdot(rawFw - rsLastF, rawSt), vdot(rawTp - rsLastTop, rawSt)) * (57.3/dt).
    set rsLastF to rawFw.
    set rsLastTop to rawTp.
    set rsW to rsW + (rawW - rsW)*min(1, dt/(rsTauW + dt)).

    // --- measured control authority: angular accel per unit input [deg/s² per 1.0] ---
    local rawAcc is (rsW - rsWLast)/dt.
    set rsWLast to rsW.
    set rsAccF to rsAccF + (rawAcc - rsAccF)*min(1, dt/(rsTauA + dt)).
    local rawUm is max(abs(rsU:x), abs(rsU:y)).
    if rawUm > 0.3 {
        local rawAN is max(abs(rawAcc:x), abs(rawAcc:y))/rawUm.
        set rsAlphaEst to rsAlphaEst + (rawAN - rsAlphaEst)*min(1, dt/(3 + dt)).
    }
    if abs(rsU:z) > 0.3 {
        local rawANR is abs(rawAcc:z)/abs(rsU:z).
        set rsAlphaEstR to rsAlphaEstR + (rawANR - rsAlphaEstR)*min(1, dt/(3 + dt)).
    }

    // gain set: normal -> bellyflop blended over rsBfBlendT (the flag flips in the middle of the AoA ramp at the handover;
    // a jump of the feed-forward 0.1 -> 0.9 and of the stiffness there kicked the attitude)
    local bfGoal is 0.
    if Bellyflop set bfGoal to 1.
    set rsBfW to rsBfW + max(-dt/rsBfBlendT, min(dt/rsBfBlendT, bfGoal - rsBfW)).
    local rawTs  is rsTs     + (rsTsB     - rsTs    )*rsBfW.
    local rawAB  is rsAlphaB + (rsAlphaBB - rsAlphaB)*rsBfW.
    local rawWM  is rsWMax   + (rsWMaxB   - rsWMax  )*rsBfW.
    local rawTL  is rsTauLag + (rsTauLagB - rsTauLag)*rsBfW.
    local rawKw  is rsKw     + (rsKwB     - rsKw    )*rsBfW.
    local rawKFF is rsKFF    + (rsKFFB    - rsKFF   )*rsBfW.

    // --- target motion [deg/s] in body axes, measured each time the target is updated (feed-forward) ---
    local rawtF is tgt:forevector.
    local rawtT is tgt:topvector.
    local rawTA is max(vang(rawtF, rsTgtF), vang(rawtT, rsTgtT)).
    if rawTA > 0.001 {
        local rawTDt is max(rsPeriod, now - rsTgtTm).
        if rawTA < rsFFJump and now - rsTgtTm < 1 set rsTgtW to rsTgtW + (v(vdot(rawtF - rsTgtF, rawTp), vdot(rawtF - rsTgtF, rawSt), vdot(rawtT - rsTgtT, rawSt))*(57.3/rawTDt) - rsTgtW)*min(1, rawTDt/(rsTauFF + rawTDt)).
        else set rsTgtW to v(0,0,0).
        set rsTgtF to rawtF.  set rsTgtT to rawtT.  set rsTgtTm to now.
    }
    else if now - rsTgtTm > 1 set rsTgtW to v(0,0,0).
    local rawFF is rsTgtW*rawKFF.
    set rawFF to v(max(-rawWM, min(rawWM, rawFF:x)), max(-rawWM, min(rawWM, rawFF:y)), max(-rsWMaxR, min(rsWMaxR, rawFF:z))).

    // --- errors [deg] in the body frame, predicted over the input delay (ship AND target move) ---
    local rawe is v(arctan2(vdot(rawtF, rawTp), vdot(rawtF, rawFw)),
                    arctan2(vdot(rawtF, rawSt), vdot(rawtF, rawFw)),
                    arctan2(vdot(rawtT, rawSt), vdot(rawtT, rawTp))).
    local rawWh is rsW + rsAccF*rawTL.
    local rawEh is rawe - rsW*rawTL - rsAccF*(0.5*rawTL^2) + rawFF*rawTL.
    local angErr is vang(rawtF, rawFw).
    local wR is max(0, min(1, (rsRollRange - angErr)/(0.5*rsRollRange))).

    local rawABR is rawAB.
    if rsAlphaEst  > 0 set rawAB  to max(rsAlphaMin, min(rsAlphaMaxL, rsAlphaFrac*rsAlphaEst)).
    if rsAlphaEstR > 0 set rawABR to max(rsAlphaMin, min(rsAlphaMaxL, rsAlphaFrac*rsAlphaEstR)).
    local rawKth is rsKth + (rsKthB - rsKth)*rsBfW.
    local rawKi  is rsKi  + (rsKiB  - rsKi )*rsBfW.
    if rsQRef <= 0 and ship:q > 0 set rsQRef to ship:q.            // reference q at controller start
    local rawKq is 1.
    if rsAlphaEst > 0 set rawKq to max(rsKqMin, min(rsKqMax, rsAlphaTune/rsAlphaEst)).
    local rawKqR is 1.                                              // roll has several times the pitch authority in the bellyflop (small roll inertia): same scaling, own tune point
    if rsAlphaEstR > 0 set rawKqR to max(rsKqMinR, min(1, rsAlphaTuneR/rsAlphaEstR)).
    set rsKqRLog to rawKqR.
    set rsKqLog to rawKq.

    // outer loop: angle error -> target rate (braking curve)
    local rawWr is v(rsWRef(rawEh:x, rawWM, rawTs, rawAB) + rawFF:x, rsWRef(rawEh:y, rawWM, rawTs, rawAB) + rawFF:y, wR*(rsWRef(rawEh:z, rsWMaxR, rawTs, rawABR) + rawFF:z)).
    local rawEW is rawWr - rawWh.

    // inner loop: rate error -> input, plus protected integrator (trim)
    local rawEhL is v(max(-rsELin, min(rsELin, rawEh:x)), max(-rsELin, min(rsELin, rawEh:y)), rawEh:z).
    local rawUp is v(rawKq*(rawKw*rawEW:x + rawKth*rawEhL:x),
                     rawKq*(rawKw*rawEW:y + rawKth*rawEhL:y),
                     rawKqR*rsKwR*rawEW:z) + rsI.
    if abs(rawe:x) < rsIRange and abs(rawUp:x) < 1 set rsI:x to max(-rsIMax, min(rsIMax, rsI:x + rawKi*rawe:x*dt)).
    if abs(rawe:y) < rsIRange and abs(rawUp:y) < 1 set rsI:y to max(-rsIMax, min(rsIMax, rsI:y + rawKi*rawe:y*dt)).
    if wR >= 1 and abs(rawe:z) < rsIRange and abs(rawUp:z) < 1 set rsI:z to max(-rsIMax, min(rsIMax, rsI:z + rsKiR*rawe:z*dt)).

    local uStar is v(rsSgnP*rawUp:x, rsSgnY*rawUp:y, rsSgnR*rawUp:z).
    set uStar to v(min(1,max(-1,uStar:x)), min(1,max(-1,uStar:y)), min(1,max(-1,uStar:z))).

    // --- fast actuator, smoothness comes from the target filter ---
    local rawd is uStar - rsUS.
    local rawm is rsSlew*dt.
    set rsUS to rsUS + v(min(rawm,max(-rawm,rawd:x)), min(rawm,max(-rawm,rawd:y)), min(rawm,max(-rawm,rawd:z))).
    set rsU  to rsU + (rsUS - rsU)*min(1, dt/(rsTauU + dt)).

    set ship:control:pitch to rsU:x.
    set ship:control:yaw   to rsU:y.
    set ship:control:roll  to rsU:z.
}

function ReRawSteerStop {
    set rsActive to false.
    set ship:control:neutralize to true.
}


function ReTermUpdate {
    parameter dt, reLift.
    local upV is up:vector.
    local vel is velocity:surface.
    local vh  is vxcl(upV, vel).

    // final approach direction: tower heading if known, else frozen velocity heading
    if reE1Term:mag < 0.5 {
        local upT is (landingzone:position - body:position):normalized.
        local nT2  is vxcl(upT, latlng(90,0):position - landingzone:position):normalized.
        if dbactive set reE1Term to vxcl(upV, nT2*cos(reApprHdg) + vcrs(upT, nT2)*sin(reApprHdg)):normalized.
        else set reE1Term to vh:normalized.
    }
    local e1 is reE1Term.
    local e2 is vxcl(upV, vcrs(upV, e1)):normalized.
    local rel is vxcl(upV, ship:position - landingzone:position).    // live target (LandAtOLM may move it)
    local aimVec is rel - e1*LngLatOffset.                           // [m] from the aim point to the ship
    local sAim is -vdot(aimVec, e1).                                 // [m] along-track distance to go (+ = aim point ahead)
    local yE   is vdot(aimVec, e2).                                  // [m] cross-track (+ = on the +e2 side of the final line)
    local vAl  is vdot(vh, e1).
    local reVh is max(1, vh:mag).
    set reTermX to -sAim.                                            // log: [m] along-track vs the aim point (- = before it)
    set reTermY to yE.                                               // log: [m] cross-track

    // --- measurements ---
    local aoaNow is vang(facing:forevector, vel).
    local wD   is max(5, -verticalspeed).                            // [m/s]  sink rate
    local dAcc is max(0.5, -vdot(reAeroV, vel:normalized)).          // [m/s²] measured drag decel
    local tauC is reTermKTau*vel:mag/dAcc.                           // [s]    decay time of the excess horizontal speed
    local gT   is body:mu / body:position:sqrmagnitude.
    if reTermLiftF <= 0 set reTermLiftF to reLift.
    set reTermLiftF to reTermLiftF + (reLift - reTermLiftF)*min(1, dt/reTermLiftTau).
    local liftUse is max(0.3, reTermLiftF).                          // [m/s²] filtered total lift

    // glide factor C (total L/D = C·cot(AoA)^n), measured from the TOTAL lift, so the bank does not change it.
    // Only while the AoA follows its command (no attitude transient in the aero accel).
    if reTermKREst <= 0 set reTermKREst to reTermKR.
    if aoaNow > 70 and aoaNow < 86 and abs(aoaNow - reAoACmd) < 1.5 and dAcc > 2 {
        local glideKMeas is min(1.6*reTermKR, max(0.6*reTermKR, reLift/dAcc*tan(aoaNow)^reTermKN)).
        set reTermKREst to reTermKREst + (glideKMeas - reTermKREst)*min(1, dt/reTermKRTau).
    }
    local glideK is reTermKREst.
    local invKN is 1/reTermKN.
    local hAbove is max(1, rAlt).
    local blendUp is min(1, max(0, (hAbove - reTermHGate)/reTermHBlend)).   // 1 above gate + blend, 0 at the gate

    // --- lateral: line following. The side force turns the ground track, so the loop steers the track toward the final line ---
    local L0   is vxcl(vel, upV + e1):normalized.                    // zero-bank lift direction
    local cDir is vcrs(vel, L0):normalized.                          // lateral command direction (same convention as path mode)
    local cDirH is vxcl(upV, cDir).
    local aRollMax is gT*tan(reRollMaxT).
    // look-ahead: lateral loop y'' = -Vh/(L*T)*y - y'/T  ->  position gain grows when L shrinks with the distance to go
    local lookDist is max(reTermLookNear, min(max(reTermLookMin, reVh*reTermLookT), reTermLookK*sqrt(sAim^2 + yE^2))).   // [m]
    local trkWant  is (e1 - e2*(yE/lookDist)):normalized.             // wanted ground track: atan(-yE/lookDist) off the final line
    local trkErr   is vang(vh, trkWant).                              // [deg]
    local turnSign is 1.
    // only the part of cDir across the track: off the final line cDir tilts (vel x (up+e1)) and its horizontal part gets a share along vh
    // (≈ sink·sin(line angle)), which flipped the sign while the track error was small (Dec-13 Stock: wrong side above 14.4 km, then a 40° yaw swing)
    local cAcross is cDirH.
    if vh:mag > 0.1 set cAcross to vxcl(vh, cDirH).
    if vdot(trkWant, cAcross) < 0 set turnSign to -1.
    set reTermTrkErr to turnSign*trkErr.
    // above the gate the cap is the lift the ship gets at the least AoA, not the lift it has now: the AoA then comes down for the bank
    local liftPot  is dAcc*glideK/tan(reAoAMinT)^reTermKN.            // [m/s²] lift at reAoAMinT
    local liftCap  is liftUse + blendUp*max(0, liftPot - liftUse).    // [m/s²]
    local aLatMax  is aRollMax + liftCap*sin(reTermYawMax).           // [m/s²]
    local aC   is turnSign*min(aLatMax, reVh*trkErr*constant:degtorad/reTermTrkT).   // [m/s²] along cDir
    local aLatLift is max(0, abs(aC) - aRollMax).                    // [m/s²] part of the lateral accel that the lift bank gives

    // --- along-track: AoA from the lift the range AND the bank need ---
    // range still flown at in-plane glide ratio r with the excess horizontal speed decaying with tau:
    //   upper bellyflop (above the gate hG):  range = v·tau + r·(h - hG) + rL·(hG - w·tau)   -> r to arrive on the final descent at the gate
    //   below the gate (landing AoA, rL):      range = (v - r·w)·tau + r·h                   -> small corrections around LandingAoA
    // distance and closing speed to the aim point in the plane (the cross-track part is flown too)
    // lift vector: in-plane share r·D, lateral share aLat -> total L/D = sqrt(r² + (aLat/D)²) = C·cot(AoA)^n; below the gate the lateral share ≤ tan(reTermYawMax)·r
    local aLnd is 78.
    if (defined LandingAoA) set aLnd to LandingAoA.
    set aLnd to min(reAoAMaxT - 1, max(reAoAMinT, aLnd)).
    local rL   is glideK/tan(aLnd)^reTermKN.                         // [-] in-plane glide ratio at the landing AoA
    local distAim is sqrt(sAim^2 + yE^2).
    local sPath   is sAim.
    local vClose  is vAl.
    if distAim > 1 {
        set sPath to distAim.
        if sAim < 0 set sPath to -distAim.
        set vClose to -vdot(vh, aimVec)/distAim.
    }
    local rUp  is (sPath - vClose*tauC - rL*(reTermHGate - wD*tauC))/max(reTermHBlend, hAbove - reTermHGate).   // [-] in-plane glide ratio to the gate
    local rLow is (sPath - vClose*tauC)/max(reTermHMin, hAbove - wD*tauC).     // [-] in-plane glide ratio from here to the ground
    local rMinG is glideK/tan(reAoAMaxT)^reTermKN.                   // [-] least glide the AoA range allows
    local latLD is aLatLift/dAcc.                                    // [-] lateral lift / drag wanted
    local tanBank is tan(reTermYawMax).
    local rUpI  is max(rMinG, rUp).
    local rLowI is max(rMinG, rLow).
    local aUp  is arctan((glideK/sqrt(rUpI^2 + latLD^2))^invKN).               // above the gate the lateral share has priority (the AoA can still fix the range later, the lateral can't: its authority goes with the horizontal speed)
    local aLow is min(aLnd + reTermDA, max(aLnd - reTermDA, arctan((glideK/sqrt(rLowI^2 + min(latLD, tanBank*rLowI)^2))^invKN))).
    local aoaRaw is min(reAoAMaxT, max(reAoAMinT, blendUp*aUp + (1 - blendUp)*aLow)).
    set reRangeErr to sPath - ((vClose - rL*wD)*tauC + rL*hAbove).   // log: [m] miss if the landing AoA were flown from here (+ = short)
    set reTermRNeed to blendUp*rUp + (1 - blendUp)*rLow.
    if reAoACmd = 0 set reAoACmd to aoaNow.
    set reAoACmd to reAoACmd + max(-reAoARateT*dt, min(reAoARateT*dt, (aoaRaw - reAoACmd)*min(1, dt/reTermAoATau))).   // soft approach, at most reAoARateT

    // --- bank (yaw) and belly roll for the lateral accel, from the measured lift ---
    local sDir is 1.
    if aC < 0 set sDir to -1.
    local rollMag  is arctan(min(abs(aC), aRollMax)/gT).
    local yawMag   is reYawRollK0*rollMag + arcsin(min(sin(reTermYawMax), aLatLift/liftUse)).
    local rollT is sDir*rollMag.
    local yawT  is sDir*min(reYawMaxT, yawMag).
    set reRollCmd to reRollCmd + max(-reRollRate*dt, min(reRollRate*dt, rollT - reRollCmd)).
    set reYawCmd  to reYawCmd  + max(-reBankRate*dt, min(reBankRate*dt, yawT - reYawCmd)).
    set reMode to "TERM".
}

function ReGuidUpdate {
    if not (defined reInit) ReGuidInit().
    local now is time:seconds.
    local dt is now - reLastT.
    if dt < 0.001 return.
    set reLastT to now.

    local upV  is up:vector.
    local gMag is body:mu / body:position:sqrmagnitude.

    // --- measured aero acceleration, lift ---
    local velO is velocity:orbit.
    local velP is reLastVelO.
    // KSP turns the game frame with the planet below ~100 km: undo that turn on the old vector
    {
        local sunV  is (sun:position - body:position):normalized.         //   (the Sun shows which way the frame turned: none, + or -)
        local poleV is (latlng(90,0):position - body:position):normalized.
        local th    is 2*constant:pi*dt/body:rotationperiod.              // [rad] planet turn since the last call
        local sP    is reSunPrev + vcrs(poleV, reSunPrev)*th.
        local sN    is reSunPrev - vcrs(poleV, reSunPrev)*th.
        local eI    is (sunV - reSunPrev):sqrmagnitude.
        local eP    is (sunV - sP):sqrmagnitude.
        local eN    is (sunV - sN):sqrmagnitude.
        if eP < eI and eP <= eN set velP to reLastVelO + vcrs(poleV, reLastVelO)*th.
        else if eN < eI and eN < eP set velP to reLastVelO - vcrs(poleV, reLastVelO)*th.
        set reSunPrev to sunV.
    }
    local aM   is (velO - velP)/dt + upV*gMag.
    set reLastVelO to velO.
    set reDtG to dt.
    set reAeroV to reAeroV + (aM - reAeroV)*min(1, dt/(reAccTau + dt)).
    local vel  is velocity:surface.
    local reLift is vxcl(vel, reAeroV):mag.

    // --- terminal window ---
    set reTerm to ship:body:atm:sealevelpressure > 0.5 and airspeed < reVTerm and rAlt > reAltEnd.
    if reTerm {
        if reGActive {
            reLogEv("ReGuid handover: V " + round(airspeed) + " m/s, alt " + round(altitude/1000,1) + " km, dist to target " + round(reArc(ship:position, TgtLandingzone:position)/1000,1) + " km (aim P2 " + round(-reXH/1000,1) + " km), heading goal lowered " + round(reRelax,1) + " deg").
            set reGActive to false.
            set landingzone to TgtLandingzone.
        }
        ReTermUpdate(dt, reLift).
        reLogRow("TERM", reTermX, reTermY, reTermKREst, 90 - vang(upV, vel), reLift, reTermTrkErr, vang(facing:forevector, vel)).
        return.
    }

    // --- path window ---
    local mustEnd is airspeed < reVEnd or rAlt < reAltEnd or not ship:body:atm:exists.
    local canStart is reLift > reLMin and ship:q > reQStart and altitude < body:atm:height.   // real aero lift only
    local active is not mustEnd and (reGActive or canStart).
    if not active {
        if reGActive { set reGActive to false. set landingzone to TgtLandingzone. }
        if ship:body:atm:exists and altitude < body:atm:height reLogRow("WAIT", 0, 0, 0, 90 - vang(upV, vel), reLift, 0, vang(facing:forevector, vel)).
        return.
    }
    if not reGActive {
        local aKeep is reAeroV.
        ReGuidInit().                                                        // fresh state at every start: nothing from burn, coast or warp is kept
        set reAeroV to aKeep.
        set reGActive to true.
        reLogEv("ReGuid start: V " + round(airspeed) + " m/s, alt " + round(altitude/1000,1) + " km, q " + round(ship:q*101.325,2) + " kPa").
        set landingzone to TgtLandingzone.
        set reE1Path to vxcl(upV, TgtLandingzone:position - ship:position):normalized.
    }
    if reWarpMaxG >= 0 and kuniverse:timewarp:mode = "PHYSICS" and kuniverse:timewarp:warp > reWarpMaxG set kuniverse:timewarp:warp to reWarpMaxG.
    local useHAC is DynamicBanking and dbactive.

    // --- frames: local (L1) and target-centred (planning); final line = +x through the target ---
    local reT is TgtLandingzone:position.
    local e1  is reE1Path.
    if useHAC {
        local upT is (reT - body:position):normalized.
        local renT is vxcl(upT, latlng(90,0):position - reT):normalized.
        set e1 to vxcl(upV, renT*cos(reApprHdg) + vcrs(upT, renT)*sin(reApprHdg)):normalized.
        if reRelax <> 0 {                                                    // heading goal moved: final line rotated toward the ship (> 0) or past the tower line (< 0, overshoot)
            local e2R is vxcl(upV, vcrs(upV, e1)):normalized.
            set e1 to (e1*cos(-reSigR*reRelax) + e2R*sin(-reSigR*reRelax)):normalized.
        }
    }
    local e2  is vxcl(upV, vcrs(upV, e1)):normalized.
    local rel is vxcl(upV, ship:position - reT).
    local py  is vdot(rel, e2).
    local vh  is vxcl(upV, vel).
    local vx  is vdot(vh, e1).
    local vy  is vdot(vh, e2).
    local reVh is max(1, vh:mag).
    local dTgt is reArc(ship:position, reT).
    local upT2 is (reT - body:position):normalized.
    local e1T  is vxcl(upT2, e1):normalized.
    local e2T  is vcrs(upT2, e1T):normalized.
    if vdot(e2T, e2) < 0 set e2T to -e2T.
    local relT is vxcl(upT2, ship:position - reT).
    local bT   is arctan2(vdot(relT, e2T), -vdot(relT, e1T)).
    local tgtL is vxcl(upV, reT - ship:position).
    local zeta is reWrap360(arctan2(vy, vx) - arctan2(vdot(tgtL, e2), vdot(tgtL, e1)) + 180) - 180.
    local psiNow is reWrap360(zeta - bT + 180) - 180.                    // [deg] heading vs final (frame-drift free)
    local xT is -dTgt*cos(bT).                                            // [m] target-centred position
    local yT is  dTgt*sin(bT).

    // --- measured state ---
    local vMag  is max(1, vel:mag).
    local foreV is facing:forevector.
    local aNow  is vang(foreV, vel).
    local LvM   is vxcl(vel, reAeroV).
    local L0d   is vxcl(vel, upV):normalized.
    local sideD is vcrs(vel, L0d):normalized.
    local phiMeas is arctan2(vdot(LvM, sideD), vdot(LvM, L0d)).           // [deg] measured effective bank
    local sA    is max(0.3, sin(aNow)).
    local aNo   is vxcl(foreV, reAeroV):mag.                              // [m/s²] force normal to the body axis
    if aNo > 3*reLMin set reEps to reEps + (max(-0.3, min(0.5, -vdot(reAeroV, foreV)*sA^2/aNo)) - reEps)*min(1, dt/(2*reTauAero + dt)).
    local pT0 is body:atm:altitudepressure(altitude)/max(1, body:atm:altitudetemperature(altitude)).
    set reEqRho to max(1e-12, pT0).
    set reEqCN  to max(1e-12, aNo/(sA^2*reEqRho*vMag^2)).                 // normal force per sin²α per (p/T)·V² (log only)
    set reMach  to vMag/sqrt(reGasK*max(1, body:atm:altitudetemperature(altitude))).
    set reEqNn  to max(1e-12, aNo/(reFTab(reMach)*reEqRho*vMag^2)).       // normal force per reFTab(M)·(p/T)·V²
    if reRA < -5 set reRA to reRTab(reMach, aNow).
    if aNo > reRAMinN set reRA to reRA + (max(-0.5, min(0.8, -vdot(reAeroV, foreV)/aNo)) - reRA)*min(1, dt/(2*reTauAero + dt)).
    set reRAOff to reRA - reRTab(reMach, aNow).                           // measured axial/normal ratio vs the table (at this Mach and AoA)
    set reEqRot to vdot(velocity:orbit - velocity:surface, vh:normalized).

    // --- effective bank per yaw command (kPhi) ---
    set reYawLagF to reYawLagF + (reYawCmd - reYawLagF)*min(1, dt/(reTauAtt + dt)).
    local yawRateC is abs(reYawCmd - reYawCmdLast)/max(dt, 0.01).
    set reYawCmdLast to reYawCmd.
    if abs(reYawLagF) > 10 and yawRateC < reKPhiRate and LvM:mag > 0.5 {
        local kNew is phiMeas/reYawLagF.
        if kNew > 0.3 and kNew < 1.5 set reKPhi to reKPhi + (kNew - reKPhi)*min(1, dt/(reTauKPhi + dt)).
    }
    set reKPhi to max(reKPhiMin, min(reKPhiMax, reKPhi)).
    set reDbgPhiM to phiMeas.
    set reEqPhi  to min(rePhiMaxH, reYawMaxB*reKPhi).                     // [deg] max effective bank
    set reSimPhi to arcsin(reKTrig*sin(reEqPhi)).                         // [deg] bank the turn is planned with

    // --- plan frame quantities ---
    local gNow is 90 - vang(upV, vel).                                    // [deg] flight path angle
    local uR is (e1*(-vy) + e2*vx):normalized.                            // lateral direction of a +psi turn
    local phiF is phiMeas.                                                // [deg] effective bank, + = turning toward +psi
    if vdot(sideD, uR) < 0 set phiF to -phiMeas.
    local phiAbs is min(85, abs(reYawCmd)*reKPhi).
    local aCap  is 90 - (90 - reAoARetMax)*sin(min(phiAbs, rePhiMaxH))/sin(rePhiMaxH).
    local aMaxA is min(reAoAMaxP, aCap).
    local aTurnTop is min(aMaxA, reAoARetMax).
    local viH  is vxcl(upV, velocity:orbit):mag.
    local gNet is gMag - viH^2/(body:radius + altitude).
    local phiEq is 90.
    if reLift > 0.1 set phiEq to arccos(max(-1, min(1, reKEq*gNet/reLift))).
    set phiEq to max(rePhiEqMin, phiEq).
    set reSimSinH to sin(min(rePhiMaxP, phiEq)).                          // the HOLD law's bank limit, also in the sim
    set reDragNow to max(0.1, -vdot(reAeroV, vel:normalized) + gMag*sin(gNow)).   // [m/s²] measured speed loss
    local hEndUse is reHEnd.                                              // [m] predicted handover altitude; a guess until the plan sim first reaches reVTerm
    if hEndUse <= 0 {
        set hEndUse to reHEndGuess.
        if RSS set hEndUse to reHEndGuessR.
    }
    local xH is -max(reD2, reBfRatio*hEndUse) + reLngPerDeg*reRelax.      // [m] P2 on the final line: far enough for the bellyflop from the predicted handover altitude
    local relaxTop is min(reRot + reHdgOverMax, arcsin(min(1, reTermYMax/max(1, -xH)))).   // [deg] most line rotation the bellyflop can still fly sideways
    set reXH to xH.
    local sideSign is reSigP.
    local yN is sideSign*yT.                                              // [m]   normalized frame: the ship's side of the final line is +y,
    local psiN is sideSign*psiNow.                                        // [deg] the turn goes toward +psi
    local phiN is sideSign*phiF.

    // --- start: side, tower rotation, final line rotated toward the ship by the share left to the bellyflop ---
    if useHAC and reRot < 0 {
        set reSigP to 1.
        if yT < 0 set reSigP to -1.
        set reSigR to reSigP.
        set reRot to abs(arctan2(yT, -xT)).
        set reRelax to min(arcsin(min(1, reTermYMax/max(1, -xH))), (1 - reKHdg)*reRot).   // (relaxTop was computed before reRot was known)
        set reAH to max(reAoAMinP, min(aMaxA, aNow)).
        set reAT to reAH.  set reAF to reAH.
        if reAoACmd = 0 set reAoACmd to aNow.
        set reSpLast to 0.
        set reRelaxLogV to reRelax.
        reLogEv("ReGuid plan: tower rotation " + round(reRot,1) + " deg, flown " + round(reRot - reRelax,1) + " deg, rest to the bellyflop; P1 " + round((-xH + reD1Gap)/1000,1) + " km, P2 " + round(-xH/1000,1) + " km before the target" + ", RSS tables " + RSS).
        return.                                                           // the frame rotates on the next call
    }

    // --- plan (HOLD every reSpPeriod, TURN and late FINAL every reSpPeriodT) ---
    local perUse is reSpPeriod.
    if reTurnOn or (reFinal and vMag < reKPerV*reVTerm) or not useHAC set perUse to reSpPeriodT.
    local closeRate is max(1, -vMag*sin(min(0, psiN))).                   // [m/s] speed toward the final line
    local turnSoon is useHAC and not reTurnOn and not reFinal and reNPlan >= 3 and yN - reY1 < closeRate*reTrigLead.   // turn start close: no new HOLD plan (it would delay the trigger check)
    if now > reSpLast + perUse and not turnSoon {
        set reSpLast to now.
        set reSimN to 0.
        set reNPlan to reNPlan + 1.
        local planDist is max(0, xH - xT).                                // [m] distance left to P2
        if useHAC and rePsiH < -900 {                                     // first plan in the rotated frame
            set rePsiH to -arctan2(yN, -xT).
            set reY1 to reY1Init*yN.
            if -rePsiH < reFinHdg {
                set reFinal to true.
                set reAF to reAoACmd.
                set reTrig to "none".
                reLogEv("ReGuid FINAL without TURN (none): V " + round(vMag) + " m/s, " + round(-xT/1000,1) + " km before the target, heading " + round(psiNow,1) + " deg vs final line").
            }
        }
        if useHAC and not reTurnOn and not reFinal {
            // HOLD 1) the plan: straight on rePsiH until reY1 from the line, turn at reSimPhi onto the line, glide to reVTerm
            local holdAoA is reAH.
            local holdTurnAoA is max(reAoATurnMin, min(aTurnTop, holdAoA)).
            local holdPlan is reFSim(xT, yN, psiN, vMag, altitude, gNow, 0, list(list("S", holdAoA, rePsiH, reY1), list("T", holdTurnAoA, reSimPhi, 0), list("G", holdAoA, 0, reVTerm))).
            local holdS is holdPlan[0].
            local holdT is holdPlan[1].
            local holdX is reXEndPlan(holdPlan, 1).
            if holdPlan[2][7] set reHEnd to max(0, holdPlan[2][4]).          // [m] predicted handover altitude (sets P2)
            local holdRangeErr is holdX - xH.
            set reYEnd to holdT[1].  set reVS to holdS[3].  set rePsiS to holdS[2].  set reXR to holdT[0].  set reVR to holdT[3].
            set reRangeErr to holdRangeErr.
            // HOLD 2) AoA: the handover at P2 (secant slope, refreshed every reNSlope plans)
            if reSlA > -0.5 or mod(reNPlan, reNSlope) = 0 {
                local slopeAoA is holdAoA + 3.
                if slopeAoA > aMaxA set slopeAoA to holdAoA - 3.
                local slopePlan is reFSim(xT, yN, psiN, vMag, altitude, gNow, 0, list(list("S", slopeAoA, rePsiH, reY1), list("T", max(reAoATurnMin, min(aTurnTop, slopeAoA)), reSimPhi, 0), list("G", slopeAoA, 0, reVTerm))).
                local slopeX is reXEndPlan(slopePlan, 1).
                if abs(slopeX - holdX) > 1 and abs(slopeAoA - holdAoA) > 0.1 set reSlA to min(-1, (slopeX - holdX)/(slopeAoA - holdAoA)).
                else if reSlA > -0.5 set reSlA to -1000.
            }
            set reAH to max(reAoAMinP, min(aMaxA, holdAoA + max(-reAStep, min(reAStep, -holdRangeErr/reSlA)))).
            // HOLD 3) turn capacity k = heading change per ln(V) of the planned turn
            if holdS[7] and holdT[7] and abs(holdS[2]) > 5 and holdT[3] < 0.99*holdS[3] set reKT to 0.5*reKT + 0.5*max(0.08, min(1.2, abs(holdS[2])/57.2958/ln(holdS[3]/holdT[3]))).
            // HOLD 4) turn start reY1 (lateral at the roll-out = 0, slope 1) and aim heading rePsiH (roll-out at P1)
            if not holdS[7] set rePsiH to max(-89, min(-1, rePsiH - rePsiStep)).   // never reaches the turn start: more toward the line
            else {
                if holdT[7] set reY1 to max(0, reY1 - holdT[1]).
                else if yN > reY1 set reY1 to reY1 + max(1000, 0.25*(yN - reY1)).   // the turn does not complete: start it earlier
                local holdLegTime is holdS[6]/max(1, 0.5*(vMag + holdS[3])).
                local holdLag is max(0, holdLegTime - reHoldTh*(1 - constant:e^(-holdLegTime/reHoldTh)))/max(0.001, holdLegTime).   // share of a heading step the HOLD law flies on this leg
                local holdTurnAngle is max(3, -0.5*(psiN + holdS[2])).
                local holdAimSlope is max(100, (yN - reY1)/sin(holdTurnAngle)^2/57.2958*holdLag).      // [m/deg] roll-out x per degree of aim heading
                if holdLag > reLagMin set rePsiH to max(-89, min(-1, rePsiH + max(-rePsiStep, min(rePsiStep, (xH - reD1Gap - holdT[0])/holdAimSlope)))).
                set rePsiH to max(psiN - rePsiWin, min(psiN + rePsiWin, rePsiH)).   // anti-windup
            }
            // HOLD 5) final line rotation reRelax (the bellyflop aligns it): only when the turn can't be flown or the AoA runs out of range authority
            set reCapShort to false.
            local relaxStep is 0.
            if mod(reNPlan, reCapEvery) = 2 {                             // a) turn now at the planned bank: how far can the heading still go?
                local capTurn is reFSim(xT, yN, psiN, vMag, altitude, gNow, phiN, list(list("T", holdTurnAoA, reSimPhi, 90)))[0].
                set reDPsiMax to capTurn[2] - psiN.
                local capNeed is max(-psiN, -rePsiH).
                if capNeed > reKTCap*reDPsiMax {
                    local capStep is capNeed - reKTCap*reDPsiMax.
                    if reNPlan >= 3 set capStep to min(reRelaxRate*reSpPeriod*reCapEvery, capStep).
                    set relaxStep to max(0, min(capStep, relaxTop - reRelax)).
                    set reCapShort to relaxStep > 0.
                }
            }
            if reNPlan >= 4 and holdT[7] and abs(holdT[1]) < max(reYTol, 0.05*yN) {   // b) energy band: AoA near its limits -> smaller / bigger turn
                local bandLo is reAoAMinP + reABandLo.
                local bandHi is reAoAMaxP - reABandHi.
                local bandErr is 0.
                if reAH > bandHi set bandErr to reAH - bandHi.
                else if reAH < bandLo set bandErr to reAH - bandLo.
                local bandStep is max(-reRelaxRateE*reSpPeriod, min(reRelaxRateE*reSpPeriod, -reKRelaxE*bandErr*reSpPeriod)).
                set relaxStep to max(-reHdgOverMax - reRelax, min(relaxTop - reRelax, relaxStep + bandStep)).
            }
            local holdConv is holdT[7] and abs(holdT[1]) < max(reYTol, 0.02*yN) and abs(holdRangeErr) < max(reXTolC, 0.02*planDist).
            if holdConv set reNConvN to reNConvN + 1.
            else set reNConvN to 0.
            local aimSat is rePsiH <= max(-89, psiN - rePsiWin) + 0.5.
            if reNConvN >= reNConv and aimSat and holdT[3] < reKCap*reVTerm and holdT[0] > xH - 0.5*reD1Gap {   // c) converged, aim saturated, roll-out after P2 below reVTerm
                local convStep is min(reRelaxRate*reSpPeriod, reKT*ln(reVTerm/max(1, holdT[3]))*57.2958/reKTCap).
                set relaxStep to max(-reHdgOverMax - reRelax, min(relaxTop - reRelax, relaxStep + max(0, convStep))).
                set reCapShort to true.
            }
            if relaxStep <> 0 {
                set reRelax to reRelax + relaxStep.
                set rePsiH to min(-1, rePsiH + relaxStep).                    // the frame rotates with the line on the next call
                if abs(reRelax - reRelaxLogV) >= 2 {
                    reLogEv("ReGuid final line rotation " + round(reRelax,1) + " deg (start " + round((1 - reKHdg)*reRot,1) + "): AoA " + round(reAH,1) + ", turn-now capacity " + round(reDPsiMax,1) + " deg, roll-out " + round(holdT[3]) + " m/s").
                    set reRelaxLogV to reRelax.
                }
            }
        }
        else if useHAC and reTurnOn and not reFinal {
            // TURN: bank so the turn ends on the final line, AoA so the handover is at P2
            local turnAoA is max(reAoATurnMin, min(aTurnTop, reAT)).
            local turnPlan is reFSim(xT, yN, psiN, vMag, altitude, gNow, phiN, list(list("T", turnAoA, rePhFB, 0), list("G", turnAoA, 0, reVTerm))).
            local turnEnd is turnPlan[0].
            local turnX is reXEnd(turnPlan[1]).
            set reHEnd to max(0, turnPlan[1][4]).
            local turnRangeErr is turnX - xH.
            set reYEnd to turnEnd[1].  set reXR to turnEnd[0].  set reVR to turnEnd[3].  set reRangeErr to turnRangeErr.
            if reSlA > -0.5 or mod(reNPlan, reNSlope) = 0 {
                local slopeAoA is turnAoA + 3.
                if slopeAoA > aTurnTop set slopeAoA to turnAoA - 3.
                local slopeX is reXEnd(reFSim(xT, yN, psiN, vMag, altitude, gNow, phiN, list(list("T", slopeAoA, rePhFB, 0), list("G", slopeAoA, 0, reVTerm)))[1]).
                if abs(slopeX - turnX) > 1 and abs(slopeAoA - turnAoA) > 0.1 set reSlA to min(-1, (slopeX - turnX)/(slopeAoA - turnAoA)).
            }
            set reAT to max(reAoATurnMin, min(aTurnTop, turnAoA + max(-reAStep, min(reAStep, -turnRangeErr/reSlA)))).
            // bank: a tighter turn ends earlier;  d(y_end)/d(bank) = Y_turn·cot(bank) per rad
            local turnLateral is max(500, abs(yN - turnEnd[1])).
            local turnSlope is turnLateral/57.2958*cos(rePhFB)/max(0.1, sin(rePhFB)).
            if turnEnd[7] set rePhFB to max(rePhiFbMin, min(reEqPhi, rePhFB - turnEnd[1]/max(1, turnSlope))).
            else set rePhFB to reEqPhi.
            if rePhFB >= reEqPhi - 0.01 and (not turnEnd[7] or turnEnd[3] < reKCapT*reVTerm) {   // full bank and still short: rotate the line (the bellyflop aligns it)
                set reRelax to reRelax + max(0, min(min(reRelaxRate*reSpPeriodT, reKT*ln(reVTerm/max(0.5*reVTerm, turnEnd[3]))*57.2958), relaxTop - reRelax)).
            }
        }
        else {
            // FINAL / STRAIGHT: wings-level glide to P2
            local finX is xT.  local finY is yN.  local finPsi is psiN.
            if not useHAC { set finX to -dTgt. set finY to 0. set finPsi to 0. }
            local finAoA is reAF.
            if finAoA < 0 set finAoA to reAoACmd.
            set finAoA to max(reAoAMinP, min(aMaxA, finAoA)).
            local finPlan is reFSim(finX, finY, finPsi, vMag, altitude, gNow, 0, list(list("G", finAoA, 0, reVTerm)))[0].
            local finEnd is reXEnd(finPlan).
            if finPlan[7] set reHEnd to max(0, finPlan[4]).
            if reSlA > -0.5 or mod(reNPlan, reNSlope) = 0 {
                local slopeAoA is finAoA + 3.
                if slopeAoA > aMaxA set slopeAoA to finAoA - 3.
                local slopeX is reXEnd(reFSim(finX, finY, finPsi, vMag, altitude, gNow, 0, list(list("G", slopeAoA, 0, reVTerm)))[0]).
                if abs(slopeX - finEnd) > 1 and abs(slopeAoA - finAoA) > 0.1 set reSlA to min(-1, (slopeX - finEnd)/(slopeAoA - finAoA)).
                else if reSlA > -0.5 set reSlA to -1000.
            }
            set reAF to max(reAoAMinP, min(aMaxA, finAoA + max(-8, min(8, -(finEnd - xH)/reSlA)))).
            set reRangeErr to finEnd - xH.
        }
        set reSimNP to reSimN.
    }

    // --- mode changes ---
    if useHAC and not reTurnOn and not reFinal and rePsiH > -900 {
        if yN <= reY1 + 0.5*closeRate*min(3, dt) and reNPlan >= 3 and not reCapShort {   // turn start reached (half a call interval early: the checks are dt apart)
            set reTurnOn to true.
            set reTrig to "turn".
            set reAT to reAH.
            set rePhFB to reSimPhi.
            set reSpLast to 0.
            set reTurnLog to list(xT, -psiN, vMag).
            reLogEv("ReGuid TURN: V " + round(vMag) + " m/s, alt " + round(altitude/1000,1) + " km, " + round(-xT/1000,1) + " km before the target, turn " + round(-psiN,1) + " deg, AoA " + round(reAoACmd,1) + ", final line rotation " + round(reRelax,1) + " deg").
        }
        else if vMag < reKLate*reVTerm {
            set reFinal to true.
            set reAF to reAoACmd.
            set reTrig to "late".
            set reSpLast to 0.
            reLogEv("ReGuid FINAL without TURN (late): V " + round(vMag) + " m/s, " + round(-xT/1000,1) + " km before the target, lat " + round(yT/1000,1) + " km, heading " + round(psiNow,1) + " deg vs final line").
        }
    }
    // heading rate toward the final line (roll-out lead: the turn goes on while the bank unwinds at reBankRate)
    if rePsiNPrev > -900 and dt < 5 set reTurnRate to reTurnRate + ((psiN - rePsiNPrev)/dt - reTurnRate)*min(1, dt/reTurnRateTau).
    set rePsiNPrev to psiN.
    local finLead is max(reFinHdg, max(0, reTurnRate)*(0.5*abs(reYawCmd)/reBankRate + reTurnLag)).   // [deg] heading still made while the bank unwinds (+ attitude lag)
    if useHAC and reTurnOn and not reFinal and psiN > -finLead {
        set reFinal to true.
        set reAF to reAoACmd.
        set reSpLast to 0.
        set reRollLog to list(xT, yN, vMag).
        reLogEv("ReGuid roll-out: V " + round(vMag) + " m/s, alt " + round(altitude/1000,1) + " km, " + round(-xT/1000,1) + " km before the target (P1 " + round((-xH + reD1Gap)/1000,1) + "), lat " + round(yT/1000,2) + " km, heading " + round(psiNow,1) + " deg vs final line, lead " + round(finLead,1) + " deg").
    }
    if not useHAC set reMode to "STRAIGHT".
    else if reFinal set reMode to "FINAL".
    else if reTurnOn set reMode to "TURN".
    else set reMode to "HOLD".

    // --- AoA ---
    local aTgt is reAoACmd.
    if reAoACmd = 0 set aTgt to aNow.
    if reFinal or not useHAC { if reAF > 0 set aTgt to reAF. }
    else if reTurnOn set aTgt to max(reAoATurnMin, min(aTurnTop, reAT)).
    else if reAH > 0 set aTgt to reAH.
    set aTgt to max(reAoAMinP, min(aMaxA, aTgt)).
    if reAoACmd = 0 set reAoACmd to aNow.
    set reAoACmd to reAoACmd + max(-reAoARate*dt, min(reAoARate*dt, aTgt - reAoACmd)).

    // --- bank: HOLD heading law, TURN bank, FINAL lateral loop ---
    local aLat is 0.
    if useHAC and reTurnOn and not reFinal set aLat to sideSign*max(reLift, 0.1)*sin(rePhFB).
    else if reFinal or not useHAC {
        // FINAL: lateral speed toward the final line, limited so it can always be stopped -> no bank limit cycle
        local aMx is max(reLift, 0.1)*sin(reFinPhi).                       // [m/s²] lateral accel at the FINAL bank limit
        local yE  is py.                                                    // [m]    + = on the +e2 side of the final line
        local vyD is min(abs(yE)/reFinTp, sqrt(aMx*abs(yE))).               // [m/s]  wanted speed toward the line
        if yE > 0 set vyD to -vyD.
        local vyP is vy + vdot(reAeroV, e2)*reFinLead.                      // [m/s]  lateral speed predicted over the bank lag
        set aLat to max(-aMx, min(aMx, (vyD - vyP)/reFinTv)).               // [m/s²]
    }
    else if rePsiH > -900 set aLat to reVh*(sideSign*rePsiH - psiNow)/(57.2958*reHoldTh).   // [m/s²] HOLD: heading law toward the aim heading
    local aVec is uR*aLat.
    local rightV is vcrs(vel, upV):normalized.
    local sgn is 1.
    if vdot(aVec, rightV) < 0 set sgn to -1.
    local phiMaxM is min(rePhiMaxP, phiEq).
    if reTurnOn and not reFinal set phiMaxM to rePhiMaxH.
    else if reFinal or not useHAC set phiMaxM to reFinPhi.
    local phi is arcsin(min(abs(aLat)/max(reLift, 0.1), sin(phiMaxM))).
    local yawRaw is sgn*min(reYawMaxB, phi/max(reKPhi, 0.3)).
    if (reFinal or not useHAC) and reFinLMin > 0 set yawRaw to yawRaw*min(1, max(0, reLift)/reFinLMin).   // FINAL: no lift, no bank (the bank angle means nothing there)
    set reYawCmd to reYawCmd + max(-reBankRate*dt, min(reBankRate*dt, yawRaw - reYawCmd)).
    reLogRow(reMode, xT, yT, psiNow, gNow, reLift, phiMeas, aNow).
}

//-----------------------Landing---------------------------///



        if LandButtonIsRunning and not LaunchButtonIsRunning and not cancelconfirmed {
            set config:ipu to 2000.
            
            unlock throttle.
            rcs off.
            set steeringManager:maxstoppingtime to 6.5*(Scale^0.6).
            ReRawSteerStop().

            set FlipCancelRunning to true.
            set goVert to false.
            set closingPID to pidLoop(0.07, 0.04, 0.055,-5,5).
            set TgtErrorStrength to 0.5.
            set VelCancel to 0.5.
            set RadarRatio to 24.
            set LndGuidVec to facing:forevector.
            set tgtError to 0.
            set TgtErrStrDiv to 1.
            set TgtErrorVector to v(0,0,0).

            set steeringManager:pitchpid:kp to 0.9.
            set steeringManager:pitchpid:ki to 0.24.
            set steeringManager:pitchpid:kd to 0.6.
            set steeringManager:yawpid:kp to 0.85.
            set steeringManager:yawpid:ki to 0.27.
            set steeringManager:yawpid:kd to 0.64.
            set steeringManager:rollpid:kd to 0.55.
            set LandingFlipStart to time:seconds.

            if abs(LngLatErrorList[0]) > 240*Scale or abs(LngLatErrorList[1]) > 80*Scale when addons:tr:hasimpact then {
                set landingzone to ship:body:geopositionof(addons:tr:IMPACTPOS:position + facing:forevector:normalized*ShipHeight).
                addons:tr:settarget(landingzone).
                set LandSomewhereElse to true.
                SetRadarAltitude().
                when vang(up:vector, -velocity:surface) < 10 and vang(up:vector, facing:forevector) < 24 then if ErrorVector:mag > ShipHeight {
                    set landingzone to ship:body:geopositionof(addons:tr:IMPACTPOS:position).
                    addons:tr:settarget(landingzone).
                }
            }

            set LandingBurnDirection to vxcl(up:vector, velocity:surface).
            if ShipType:contains("Block1") and not ShipType:contains("EXP") {HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).}
            else {Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).}
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            }
            set ThrottleMin to 0.38.
            if STOCK {
                set FlipAngleFactor to 0.6.
                set CatchVS to -0.4.
            }
            else if KSRSS {
                set FlipAngleFactor to 0.5.
                set CatchVS to -0.45.
            }
            else {
                set FlipAngleFactor to 0.6.
                set CatchVS to -0.5.
            }
            
            wait 0.001.

            addons:tr:settarget(landingzone).
            SetRadarAltitude().
            if airspeed > 130 set staggerDelay to 0.3. else set staggerDelay to 0.8.
            when time:seconds > LandingFlipStart + staggerDelay*1.2 then {
                ShipLandInit().
                when true then { ShipLandGuidance(). return slGActive. }
                lock throttle to slThrot. 
                for raptor in SLEngines { slActuateOff(raptor). }                 // back to centre when the flip control takes over
            }

            if ship:body:atm:sealevelpressure > 0.5 {
                sCMNTank:shutdown.
                if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleEnginesFX"):SetField("thrust limiter", 0).
                if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleEnginesFX"):SetField("thrust limiter", 0).
                if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleEnginesFX"):SetField("thrust limiter", 0).
                if abs(LngLatErrorList[0]) > 120*Scale or (abs(LngLatErrorList[1]-20) > 80*Scale and RSS) or (abs(LngLatErrorList[1]) > 80 and not RSS) {
                    set LandSomewhereElse to true.
                    SetRadarAltitude().
                    LogToFile("Landing parameters out of bounds (Lng: " + LngLatErrorList[0] + "m,Lat: " + LngLatErrorList[1] + "m), Landing Off-Target").
                }
                wait 0.001.
                lock throttle to slFlipThrMin.
                if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                if random() < SLIgnCha/60 if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleEnginesFX"):SetField("thrust limiter", 100).
                setflaps(33, 66, 1, 10).
                when time:seconds > LandingFlipStart + staggerDelay/1.8 then {
                    if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                    if random() < SLIgnCha/60 if SLEngines[1]:hassuffix("activate")  SLEngines[1]:getmodule("ModuleEnginesFX"):SetField("thrust limiter", 100).
                    when time:seconds > LandingFlipStart + staggerDelay then {
                        if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
                        if random() < SLIgnCha/60 if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleEnginesFX"):SetField("thrust limiter", 100).
                        if not (TargetOLM = "False") {
                            sendMessage(Vessel(TargetOLM), "ExtendMechazillaRails").
                            sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + 1*Scale + ", 2")).
                        }
                    }
                }
            } 
            else {
                set FlipAngleFactor to 0.75.
                set CancelVelocityHasStarted to true.
            }
            when time:seconds > LandingFlipStart + 1.5 then if SLactive < 3 set steeringManager:maxstoppingtime to steeringManager:maxstoppingtime * round(SLactive^0.5,3).
            when vang(facing:forevector,up:vector) < 85 then setflaps(0, 87, 1, 5).

            InhibitButtons(1, 1, 1).
            set SteeringManager:ROLLCONTROLANGLERANGE to 15.
            set STEERINGMANAGER:PITCHTS to 0.8.
            set STEERINGMANAGER:YAWTS to 0.8.
            set FlipAngle to vang(-velocity:surface, ship:facing:forevector).
            if FlipAngle < 45 {set FlipAngle to 45. set FlipAngleFactor to 0.8.}
            set LandingForwardDirection to facing:forevector.
            set LandingLateralDirection to facing:starvector.
            set LandingBurnStarted to false.
            set landingRatio to 0.
            set ShipLanded to false.
            set LandingFlipTime to 2.2.
            if KSRSS {
                set LandingFlipTime to 2.4.
            } else if RSS {
                set LandingFlipTime to 3.2.
                if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") set LandingFlipTime to 2.9.
            }
            set maxDecel to 0.
            set maxG to 4.
            set DesiredDecel to 0.

            set message1:text to "<b>Performing Landing Flip..</b>".
            set message2:text to "<b><color=green>Engine Light-Up confirmed..</color></b>".
            set message3:text to "".
            set Hover to false.
            set Slow to false.
            wait 0.
            

            when cAbort then {
                set LandSomewhereElse to true.
                if addons:tr:hasimpact if (addons:tr:impactpos:position - landingzone:position):mag < 2* ShipHeight 
                    set landingzone to ship:body:geoPositionOf(landingzone:position + vxcl(up:vector, velocity:surface)*10*Scale + vxcl(up:vector, ship:position - landingzone:position)).
                ADDONS:TR:SETTARGET(landingzone).
                SetRadarAltitude().
                when verticalspeed > -20 and RadarAlt < ShipHeight*1.5 then {
                    GEAR on.
                }
            }

            when RadarAlt < ShipHeight then if not LandSomewhereElse if TgtErrorVector:mag > ShipHeight set cAbort to true.

            if not (TargetOLM = "false") and GfC and TargetOLM when LandSomewhereElse then set cAbort to true.
            
            when time:seconds > LandingFlipStart + 1.2 then if (SLactive < 3 and not RSS) or (SLactive < 2) set cAbort to true.

            if not (TargetOLM = "false") {
                when vAng(facing:forevector, up:vector) < 5 and Vessel(TargetOLM):distance < 2000 then {
                    HUDTEXT("Distance Check 1", 3, 2, 15, white, false).
                    if PadB {
                        if vxcl(up:vector, Tank:position - Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2")[0]:position):mag + 0.5*LngLatOffset > 4.2*ShipHeight {
                            set LandSomewhereElse to true.
                            set cAbort to true.
                            SetRadarAltitude().
                            HUDTEXT("Mechazilla too far away ("+vxcl(up:vector, Tank:position - Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2")[0]:position):mag+"m)", 3, 2, 20, red, false).
                        } else {
                            set landingzone to ship:body:geoPositionOf(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2")[0]:position).
                            ADDONS:TR:SETTARGET(landingzone).
                            when groundspeed < 3*Scale then {
                                HUDTEXT("Distance Check 2", 3, 2, 15, white, false).
                                set steeringManager:pitchpid:kp to 1.2.
                                set steeringManager:pitchpid:ki to 0.2.
                                set steeringManager:pitchpid:kd to 0.6.
                                if vxcl(up:vector, Tank:position - Vessel(TargetOLM):partsnamed("PadB.Chopsticks")[0]:position):mag > 2.6*ShipHeight {
                                    set LandSomewhereElse to true.
                                    set cAbort to true.
                                    SetRadarAltitude().
                                    HUDTEXT("Mechazilla too far away ("+vxcl(up:vector, Tank:position - Vessel(TargetOLM):partsnamed("PadB.Chopsticks")[0]:position):mag+"m)", 3, 2, 20, red, false).
                                }
                            }
                        }
                    }
                    else  {
                        if vxcl(up:vector, Tank:position - Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position):mag > 2.5*ShipHeight and vAng(vxcl(up:vector, Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position - Tank:position), LandingForwardDirection) < 90 {
                            set LandSomewhereElse to true.
                            set cAbort to true.
                            SetRadarAltitude().
                            HUDTEXT("Mechazilla too far away ("+vxcl(up:vector, Tank:position - Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position):mag+"m)", 3, 2, 20, red, false).
                        } else {
                            set landingzone to ship:body:geoPositionOf(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position).
                            ADDONS:TR:SETTARGET(landingzone).
                            when groundspeed < 3*Scale then {
                                HUDTEXT("Distance Check 2", 3, 2, 15, white, false).
                                set steeringManager:pitchpid:kp to 1.2.
                                set steeringManager:pitchpid:ki to 0.2.
                                set steeringManager:pitchpid:kd to 0.6.
                                if vxcl(up:vector, Tank:position - Vessel(TargetOLM):partsnamed("SLE.SS.OLIT.MZ")[0]:position):mag > 2.4*ShipHeight {
                                    set LandSomewhereElse to true.
                                    set cAbort to true.
                                    SetRadarAltitude().
                                    HUDTEXT("Mechazilla too far away ("+vxcl(up:vector, Tank:position - Vessel(TargetOLM):partsnamed("SLE.SS.OLIT.MZ")[0]:position):mag+"m)", 3, 2, 20, red, false).
                                }
                            }
                        }
                    }
                }
            }
            set CancelVelocityHasFinished to false.
            if defined watchdog {
                Watchdog:deactivate().
            }
            LogToFile("Landing Procedure started. Starting Landing Flip Now!").
            
            when vang(-velocity:surface, ship:facing:forevector) < FlipAngleFactor * FlipAngle then {
                when airspeed < 65 then setflaps(85, 85, 1, 0).
                if not (TargetOLM = "false") and not (LandSomewhereElse) and not (FindNewTarget) {
                    if PadB {
                        if (ShipType:contains("Block3")) and not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 9.3.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 13.8.
                        }
                        else if (ShipType:contains("Block2")) and not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 9.8.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 16.3.
                        }
                        else if ShipSubType:contains("Block2") and not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 8.4.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 13.8.
                        }
                        else if not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 7.2.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) - 10.8.
                        }
                        else {
                            if not RSS lock RadarAlt to vdot(up:vector, Nose:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) + 2.2.
                            else lock RadarAlt to vdot(up:vector, Nose:position - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position) + 3.2.
                        }
                    }
                    else {
                        if (ShipType:contains("Block3")) and not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 9.5.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 13.8.
                        }
                        else if (ShipType:contains("Block2")) and not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 9.8.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 16.3.
                        }
                        else if ShipSubType:contains("Block2") and not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 8.4.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 13.8.
                        }
                        else if not AFTONLY {
                            if not RSS lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 7.2.
                            else lock RadarAlt to vdot(up:vector, FLflap:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) - 10.8.
                        }
                        else {
                            if not RSS lock RadarAlt to vdot(up:vector, Nose:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) + 2.2.
                            else lock RadarAlt to vdot(up:vector, Nose:position - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position) + 3.2.
                        }
                    }
                }
                set slTowerRef to true.
                if not slGActive {
                    set ship:control:neutralize to true.
                
                    set LandingBurnStarted to true.
                    lock throttle to max(min(LandingThrottle(),1),0).
                }
                
                

                if TargetOLM and not cAbort {
                    when RadarAlt < 24 * ShipHeight then {
                        when RadarAlt < 22 * ShipHeight then {
                            if PadB sendMessage(Vessel(TargetOLM), "MechazillaArms,9.8,10,90,true").
                            else sendMessage(Vessel(TargetOLM), "MechazillaArms,8.5,10,90,true").
                            sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,2," + round(5 * Scale, 2) + ",true")).
                            sendMessage(Vessel(TargetOLM), ("RetractSQD")).
                            set lastAngleTime to time:seconds.
                        }

                        when RadarAlt < 2.85 * ShipHeight then {
                            if not Shipsubtype:contains("Block2") and not ShipType:contains("Block2") and not ShipType:contains("Block3") setflaps(0, 85, 1, 0).
                            set steeringManager:maxstoppingtime to 0.9*Scale.
                        }
                        when RadarAlt < 0.8 * ShipHeight then {
                            set steeringManager:maxstoppingtime to 0.6*Scale.
                        }

                        set SentTime to time:seconds.
                        set updateShipRot to time:seconds.
                        set curShipRot to ShipRot.
                        when RadarAlt < 7 * ShipHeight and RadarAlt > 0.05 * ShipHeight then {
                            set angle to ClosingAngle().
                            if updateShipRot + 0.5 < time:seconds {
                                set curShipRot to ShipRot.
                                set updateShipRot to time:seconds.
                            }
                            if SentTime + 0.25 < time:seconds {
                                if not ShipLanded and RadarAlt > 0.04 * ShipHeight sendMessage(Vessel(TargetOLM), ("MechazillaArms," + round(curShipRot, 1) + ", 10," + angle + ",true")).
                                set SentTime to time:seconds.
                            }
                            if not ShipLanded preserve.
                        }
                            when RadarAlt <  0.03 * ShipHeight then {
                                set curShipRot to ShipRot.
                                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + round(curShipRot, 1) + ",10,24,false")).
                                sendMessage(Vessel(TargetOLM), ("CloseArms")).
                            }
                        if LandSomewhereElse {
                            set quickstatus3:pressed to true.
                        }
                    }
                }
                else {
                    when ship:groundspeed > 44 and not (TargetOLM = "false") then {
                        set LandSomewhereElse to true.
                    }
                    when verticalspeed > -20 and RadarAlt < ShipHeight*1.5 then {
                        GEAR on.
                    }
                }
                if ship:body:atm:sealevelpressure < 0.5 {
                    when LngError < 25 or vang(up:vector, facing:forevector) < 20 and ship:groundspeed < 25 and RSS then {
                        if not SHipType:contains("SN") for eng in VACEngines {
                            eng:shutdown.
                        }
                        set CancelVelocityHasFinished to true.
                        set t to time:seconds.
                    }
                }
            }

            when RadarAlt < 30*Scale then if LandSomewhereElse or cAbort SetRadarAltitude().
            when RadarAlt < 15*Scale then if LandSomewhereElse or cAbort SetRadarAltitude().
            when RadarAlt < 5*Scale then if LandSomewhereElse or cAbort SetRadarAltitude().
            
            when ((verticalspeed > -24 and throttle < ThrottleMin + 0.05 and ship:groundspeed < 6 and ThrottleMin * 3 * max(SLEngines[0]:availablethrust, 0.000001) / ship:mass > Planet1G and RadarAlt < 2*ShipHeight) or (verticalSpeed > -24 and throttle < 0.58)) and (not slGActive or slDropOk) then {
                if SLActive > 2 and SLEngines[0]:hassuffix("activate") {
                    SLEngines[0]:shutdown.
                    SLEngines[0]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                }
                LogToFile("1st engine shutdown; performing a 2-engine landing..").
                set twoSL to true.
                set ThrottleMin to 0.33.
                if RSS set ThrottleMin to 0.22.
                if LandSomewhereElse set ThrottleMin to ThrottleMin * 1.4.
                wait 0.
                if SLEngines[0]:hassuffix("activate") if SLEngines[0]:thrust > 50 set twoSL to false.
                when (ThrottleMin * 2 * max(SLEngines[0]:availablethrust, 0.000001) / ship:mass > Planet1G and throttle < ThrottleMin + 0.003 and ship:groundspeed < 1 * Scale and verticalspeed > -8 * Scale and RadarAlt > 5 or (verticalSpeed > 6*CatchVS*(Scale-0.6) and throttle < 0.5)) and not slHolding then {   // not while holding over the arms (1 engine can't hover: Dec-14 sank below the arms 5 m off)
                    SLEngines[2]:shutdown.
                    SLEngines[2]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                    LogToFile("2nd engine shutdown; performing a single engine landing..").
                    set oneSL to true.
                    set twoSL to true.
                    set Slow to false.
                    set Hover to false.
                }
            }
            set AngleAbort to false.
            when verticalspeed > CatchVS * 3 and RadarAlt < 12 * Scale and vAng(facing:forevector, up:vector) > 24 then set AngleAbort to true.

            until verticalspeed > CatchVS and RadarAlt < 0.6 * Scale and ship:groundspeed < 2.5*Scale or AngleAbort or ((ship:status = "LANDED" or ship:status = "SPLASHED") and verticalspeed > -0.1) {
                SendPing().
                if config:ipu < 1500 set config:ipu to 1800.
                if ship:body:atm:sealevelpressure > 0.5 and not GfC {
                    if ErrorVector:MAG > (2 * RadarAlt + 20) and RadarAlt > 55 and not (LandSomewhereElse) or RadarAlt < -1.2*Scale and not (LandSomewhereElse) {
                        set LandSomewhereElse to true.
                        HUDTEXT("Distance Abort..", 3, 2, 20, yellow, false).
                        SetRadarAltitude().
                        LogToFile("Uh oh... Landing Off-Target").
                    }
                }
                else if not GfC {
                    if ErrorVector:MAG > 2 * RadarAlt + 10 and not LandSomewhereElse and RadarAlt < 250 {
                        set LandSomewhereElse to true.
                        HUDTEXT("Relative Distance Abort..", 3, 2, 20, yellow, false).
                        LogToFile("Uh oh... Landing Off-Target").
                    }
                }
                if RadarAlt > 5 {
                    LogToFile("Re-Entry Telemetry").
                    BackGroundUpdate().
                }
                else if verticalSpeed > -5 {
                    set DesiredDecel to 11 - Planet1G.
                }
                if KUniverse:activevessel = ship {}
                else {
                    HUDTEXT("Setting focus to Ship..", 3, 2, 20, yellow, false).
                    KUniverse:forceactive(ship).
                }
                wait 0.01.
            }
            if not (TargetOLM = "False") {
                wait 0.001.
                set t to time:seconds.
                until time:seconds > t + 3 and (verticalSpeed > -0.1 or RadarAlt < 1) or (ship:status = "LANDED" or ship:status = "SPLASHED") and verticalspeed > -0.1 or RadarAlt < -1 or ShipLanded or AngleAbort {
                    SendPing().
                    BackGroundUpdate().
                    print "slowly lowering down ship..".
                    rcs on.
                    if alt:radar < 2 and verticalSpeed > -0.1 set ShipLanded to true.
                    if time:seconds > t+3.5 set t to time:seconds.
                    wait 0.04.
                }
                set LngLatErrorList to LngLatError().
                wait 1.
                if RadarAlt < -1 and ErrorVector:mag < 10 * Scale {
                    set LandSomewhereElse to true.
                    SetRadarAltitude().
                    LogToFile("Uh oh... Ship not caught..").
                    lock steering to LandingVector().
                    lock throttle to max(min(LandingThrottle(),1),0).
                    until ship:status = "LANDED" and verticalspeed > -0.01 {
                        SendPing().
                        LogToFile("Re-Entry Telemetry").
                        BackGroundUpdate().
                        if KUniverse:activevessel = ship {}
                        else {
                            HUDTEXT("Setting focus to Ship..", 3, 2, 20, yellow, false).
                            KUniverse:forceactive(ship).
                        }
                        rcs on.
                        wait 0.01.
                    }
                }
                sendMessage(Vessel(TargetOLM), "RetractMechazillaRails").
            }
            print "Ship Landing Confirmed!".
            set ShipLanded to true.
            LogToFile("Ship Landing Confirmed!").
            if not (TargetOLM = "false") 
                if Vessel(TargetOLM):distance < 1800 unlock PositionError.



//------------------Landing Loop-----------------------///
function ClosingAngle {
    set angle1 to (3/(1+constant:e^(-2*((RadarRatio) - 4.2)))) + 3.
    set angle2 to (4/(1+constant:e^(-5*((RadarRatio) - 2.1)))) + 3.
    set angle3 to (2/(1+constant:e^(-8*((RadarRatio) - 0.1)))).
    set angle to angle1*angle2*angle3.
    if angle > 80 set angle to 80.
    
    if time:seconds > lastAngleTime + 0.1 set lastAngle to angle.
    set lastAngleTime to time:seconds.
    return round(angle,1).
}


function ShipLandInit {
    // max gimbal before the flip: range·limit of each SL engine (the stagger has set all limits to 100; actuate out is still on, so the
    // deflection read now is the actuated-out angle, logged as a cross-check)
    set slGimbMax to 0.
    for gimbEng in SLEngines {
        if gimbEng:hassuffix("hasgimbal") {
            if gimbEng:hasgimbal {
                local gimbMod is gimbEng:gimbal.
                local gimbLim is 100.
                if gimbMod:hassuffix("limit") set gimbLim to gimbMod:limit.
                set slGimbMax to max(slGimbMax, gimbMod:range*gimbLim/100).                                         // [deg]
            }
        }
    }
    set slFlipGimbK to slFlipGimbScale(slFlipThr).
    slLogEv("gimbal at the flip start: max " + round(slGimbMax, 1) + " deg (range·limit), flip pitch input x" + round(slFlipGimbK, 2) + " (tuned with " + slFlipGimbRef + " deg)").
    if slActuateTxt <> "" slLogEv("actuate out toward the CoM before ignition (engines 2, 1, 0): " + slActuateTxt).
    if SLEngines:length > 0 {
        if SLEngines[0]:hasmodule("ModuleSEPRaptor") {
            local logSep is SLEngines[0]:getmodule("ModuleSEPRaptor").
            slLogEv("ModuleSEPRaptor fields: " + logSep:allfieldnames:join(", ")).
            if logSep:hassuffix("allhiddenfieldnames") slLogEv("ModuleSEPRaptor hidden fields: " + logSep:allhiddenfieldnames:join(", ")).
            else slLogEv("ModuleSEPRaptor hidden fields: not readable (kOS < 1.6), actuate travel " + slActuateMax + " deg from the knob").
        }
    }
    set slPhase      to "FLIP".
    set slTerminal   to false.
    set slBInit      to false.
    set slHT         to slEndHeight.                                        // FLIP: no gate (the gate starts with the burn)
    set slHolding    to false.
    set slHoldTime   to 0.
    set slLastT      to time:seconds.
    set slDist       to v(0,0,0).
    set slLastVel    to slToSurf(velocity:surface).
    set slLastThrAcc to v(0,0,0).
    set slLastAtot   to v(0,0,0).
    set slLastE      to -999.
    set slW          to 0.
    set slQ          to 0.
    set slWT         to 0.
    set slLastFw     to facing:forevector.
    set slQY         to 0.
    set slQR         to 0.
    set slFlipER     to 0.
    set slLastStar   to facing:starvector.
    set slFlipEY     to 0.
    set slFlipARatio to 1.
    set slFlipQPrev  to 0.
    set slFlipUPrev  to 0.
    set slFlipTA     to 0.
    set slFlipT0     to time:seconds.
    set slThrot      to slFlipThr.
    set slGimbCorr   to 0.
    set slFlipU      to slFlipThr.
    set slFlipNext   to 0.
    set slFlipEngF   to 0.
    set slFlipHDir   to vxcl(up:vector, facing:forevector).                 // flip plane: the push goes along the nose direction
    if slFlipHDir:mag < 0.05 set slFlipHDir to vxcl(up:vector, velocity:surface).
    set slFlipHDir   to slFlipHDir:normalized.
    set slFlipStarRef to vcrs(up:vector, slFlipHDir):normalized.            // roll hold: starvector stays perpendicular to the flip plane (same side as now)
    if vdot(slFlipStarRef, facing:starvector) < 0 set slFlipStarRef to -slFlipStarRef.
    set slDist       to slToSurf(-velocity:surface:normalized*0.95*body:mu/body:position:sqrmagnitude).   // near terminal speed: drag ~ g
    set slSteer      to facing.
    set slArms       to false.
    set slArmsRate   to v(0,0,0).
    set slArmsLastFw to facing:forevector.
    set slArmsDir    to facing:forevector.
    set slHFF        to v(0,0,0).
    set slHPhase     to "FLIP".
    set slBrkSlow    to false.
    set slGoRet      to false.
    set slNoseTipT    to 0.
    set slNoseTipRate to v(0,0,0).
    set slGoSimNext  to 0.
    set slGoSimDir   to 0.
    set slGoErr      to 0.
    set slGActive     to true.
    set slLogE1      to vxcl(up:vector, facing:forevector).
    set slLogAF      to v(0,0,0).
    set slLogPhase   to "".
    set slLogAbort   to false.
    set slFlipE      to 0.
    set slLogLast    to 0.
    set slDropOk     to false.
    set slHVDes      to v(0,0,0).
    unlock steering. 
}

function ShipLandGuidance {
    local now is time:seconds.
    local dt is now - slLastT.
    if dt < 0.001 return.
    set slLastT to now.
    set ShipRot to GetShipRotation().
    set RadarRatio to max(0.02,RadarAlt/ShipHeight).

    if cAbort or LandSomewhereElse {  
        slLogWatch().
        set slGActive to false.
        set ship:control:neutralize to true.
        lock steering to LandingVector().
        lock throttle to max(min(LandingThrottle(),1),0.23).
        return.
    }

    local upV  is up:vector.
    local gMag is body:mu / body:position:sqrmagnitude.
    local aMax is max(ship:availablethrust / max(ship:mass, 0.001), 0.001).
    local tAx  is slThrustAxis().
    set slThrActual to slThrustActual().
    set slTAxOff to vang(tAx, facing:forevector).
    // engine out: the off-centre thrust needs a steady gimbal trim
    local trimEngOn is 0.
    for trimEng in SLEngines { if trimEng:hassuffix("thrust") { if trimEng:thrust > 0.1 set trimEngOn to trimEngOn + 1. } }
    // nose tip (tan of the tilt, horizontal vector) and its rate, for the BRK prediction
    local noseTipNow is vxcl(upV, facing:forevector)/max(0.1, vdot(facing:forevector, upV)).
    if slNoseTipT > 0 set slNoseTipRate to slNoseTipRate + ((noseTipNow - slNoseTipLast)/max(0.01, now - slNoseTipT) - slNoseTipRate)*min(1, dt/0.2).
    set slNoseTipLast to noseTipNow.
    set slNoseTipT to now.
    // on the arms (stays on): the 2 -> 1 engine switch, below slArmsH above the arms, or all engines off
    if not slArms and slPhase = "TERM" and not slHolding and (oneSL or trimEngOn = 0 or slHeightAboveArms() < slArmsH) {
        set slArms to true.
        set slArmsDir to facing:forevector.
    }
    if slTrimMax > 0 and slGimbModel and slPhase <> "FLIP" and not slArms and trimEngOn > 0 and trimEngOn < SLEngines:length and slThrActual:mag > 0.1 {
        if not slTrimOn {
            set slTrimVec to vxcl(facing:forevector, tAx).                  // start from the geometric offset
            set slTrimOn to true.
        }
        set slTrimVec to slTrimVec + (vxcl(facing:forevector, slThrActual:normalized) - slTrimVec)*min(1, dt/slTrimTau).
        if slTrimVec:mag > sin(slTrimMax) set slTrimVec to slTrimVec:normalized*sin(slTrimMax).
    }
    else set slTrimOn to false.

    // --- disturbance ---
    local velS  is slToSurf(velocity:surface).
    local aMeas is (velS - slLastVel)/dt.
    local alpha is dt/(slDistTau + dt).
    local thrMeasSurf is slLastThrAcc.
    if slGimbModel set thrMeasSurf to slToSurf(slThrActual).               // gimbal side force is thrust, not a disturbance
    set slDist    to slDist + (aMeas - thrMeasSurf - v(-gMag,0,0) - slDist)*alpha.
    set slLogAF   to slLogAF + (aMeas - v(-gMag,0,0) - slLogAF)*min(1, dt/(0.2 + dt)).   // log: measured specific force
    set slLastVel to velS.
    local dRaw is slFromSurf(slDist).
    local dVec is upV*vdot(dRaw, upV)*slDistGainV + vxcl(upV, dRaw)*slDistGainH.

    // --- state relative to the catch point ---
    local tgt is slTarget().
    local rel is vxcl(upV, slRefPoint() - tgt) + upV*slHeightAboveArms().
    local vel is velocity:surface.
    local aLast is slFromSurf(slLastAtot).
    // vertical lead is capped: it feeds the last command back (aLast) with a gain of about 6*lead/tau + 6*(lead/tau)^2 per tick,
    // above 1 the vertical command flips sign every tick
    local leadV is min(slLead, slLeadVK*max(slTgo, slTermTauV)).
    set rel to rel + vxcl(upV, vel*slLead + aLast*(0.5*slLead^2)) + upV*vdot(upV, vel*leadV + aLast*(0.5*leadV^2)).
    set vel to vel + vxcl(upV, aLast)*slLead + upV*vdot(upV, aLast)*leadV.

    // vertical reference: the burn (Apollo law) ends at the gate, slGateH above slEndHeight, sinking at slGateVS with the segment decel.
    // From TERM on the reference point moves: down at the gate speed to the gate, then constant decel aSeg = (vG² - vC²)/(2·slGateH)
    // to -CatchVS at slEndHeight, then at -CatchVS to slFloor. TERM PD around a point moving at vG over tgo is the Apollo law itself.
    // FLIP: no gate. Its fixed start height (FlipAltitude) left 11.8 s instead of 15 s to the gate; the vertical demand reached aMax during the
    // flip, the vertical priority took all the horizontal room (hMax -> 0) and the flip end tilt went -31° -> +2° under the turning nose
    // (Dec-18 Stock v33: nose to -36°, 6.9 s flip, handover at 99 m). From the handover the burn has thrust to spare for the gate (sim: 13 of 18 m/s²).
    local gateH is max(0, slGateH).                                       // [m]
    if slPhase = "FLIP" set gateH to 0.
    local vSinkG is -CatchVS.                                             // [m/s] sink speed at the gate (+ = down)
    if gateH > 0 set vSinkG to max(-CatchVS, slGateVS).
    local aSeg is 0.                                                      // [m/s²] up, below the gate
    if gateH > 0 set aSeg to max(0, vSinkG^2 - CatchVS^2)/(2*gateH).
    local vRefZ is -vSinkG.                                               // [m/s] reference vertical speed (+ = up)
    local aRefZ is aSeg.                                                  // [m/s²] reference vertical accel (BURN: at the gate)
    local tSegFull is 0.                                                  // [s]   gate -> slEndHeight
    if gateH > 0 set tSegFull to 2*gateH/max(0.1, vSinkG - CatchVS).
    set slHolding to false.
    if slTerminal {
        local hSeg is slHT - slEndHeight.                                 // [m] reference above the end height
        set vRefZ to CatchVS.
        set aRefZ to 0.
        if gateH > 0 and hSeg >= gateH set vRefZ to -vSinkG.
        else if gateH > 0 and hSeg > 0 {
            set vRefZ to -sqrt(CatchVS^2 + 2*aSeg*hSeg).
            set aRefZ to aSeg.
        }
        if gateH > 0 {
            if hSeg >= gateH set slTCatch to (hSeg - gateH)/max(0.1, vSinkG) + tSegFull.
            else if hSeg > 0 set slTCatch to 2*hSeg/max(0.1, -vRefZ - CatchVS).
            else set slTCatch to 0.
        }
        else set slTCatch to max(0, slTgo).
        if hSeg <= 0.01 and vxcl(upV, slRefPoint() - tgt):mag > slHoldR and slHoldTime < slHoldTMax {   // at the end height, not over the catch point yet: wait above the arms (the catch ends at RadarAlt < 0.6)
            set slHolding to true.
            set slHoldTime to slHoldTime + dt.
            set vRefZ to 0.
            set aRefZ to 0.
        }
        else set slHT to max(slFloor, slHT + vRefZ*dt).
    }
    local dz is vdot(rel, upV) - slHT.
    local vz is vdot(vel, upV).
    local rT is upV*slHT.
    local vT is upV*vRefZ.
    local S  is -(vz + vRefZ).                                            // [m/s] Apollo closing speed (= sink + gate speed in BURN)
    local sinkOver is sqrt(max(0, vz^2 - vRefZ^2)).                       // [m/s] sink the burn still has to remove (energy)
    if vz > 0 set sinkOver to 0.

    if not slBInit {
        // [s] burn time: the Apollo start demand 6S/T - 12dz/T² (+ aT) is the share 6(k-1)/k² (k = slTgoK) of the constant decel the sink above
        // the gate speed needs, (vz² - vG²)/(2dz). Gate off: the same as k·2dz/S (k 1: constant decel, k 2: old Klumpp 4dz/S).
        // (v32 used k·2dz/S with S = sink + gate speed: the gate speed went into S², start demand 12.8 instead of 9.6 m/s² -
        //  Dec-18 Stock: vz -52 at 243 m instead of -64, the flip end tilt moved up under the turning nose, it swung to -61°)
        local tgoQ is 6*(slTgoK - 1)/max(0.01, slTgoK^2).                    // [-]
        local hAccPlan is slHNeedK*gMag*tan(slHNeedTilt).                   // [m/s²]
        local hRelNow is vxcl(upV, rel).
        local hVelNow is vxcl(upV, vel).
        local hStopPos is hRelNow + hVelNow*(hVelNow:mag/(2*hAccPlan)).    // [m] where braking the horizontal speed ends
        local tgoHor is hVelNow:mag/hAccPlan + 2*sqrt(hStopPos:mag/hAccPlan) + slHNeedMarg.
        // the vertical lead depends on tgo (leadV = min(slLead, slLeadVK·max(tgo, slTermTauV))): plan twice, the 2nd time with the lead the new tgo gives
        // (Dec-18 RSS: planned with the flip's 18 s -> lead 0.63 s, new tgo 3.7 s -> lead 0.34 s: dz +17 m on the next tick, the plan asked 3.7 instead of 13 m/s²)
        local vzRaw is vdot(velocity:surface, upV).                          // [m/s]
        local aLastZ is vdot(aLast, upV).                                    // [m/s²]
        local tgoLead is leadV.                                              // [s]
        from { local tgoIt is 0. } until tgoIt >= 2 step { set tgoIt to tgoIt + 1. } do {
            local tgoDz is dz + vzRaw*(tgoLead - leadV) + aLastZ*(tgoLead^2 - leadV^2)/2.   // [m]
            local tgoVz is vz + aLastZ*(tgoLead - leadV).                    // [m/s]
            local tgoS is -(tgoVz + vRefZ).                                  // [m/s]
            local tgoSink is 0.                                              // [m/s]
            if tgoVz < 0 set tgoSink to sqrt(max(0, tgoVz^2 - vRefZ^2)).
            local tgoNeed is tgoSink^2/(2*max(tgoDz, 0.1)).                  // [m/s²]
            local tgoBurn is slSolveTgo(max(tgoDz, 0.1), tgoS, max(0.1, tgoQ*tgoNeed - aRefZ)).
            set slTgo to min(max(tgoBurn, tgoHor - tSegFull), 4*max(tgoDz, 0.1)/max(tgoS, 1)).   // the gate segment also gives the horizontal time
            set tgoLead to min(slLead, slLeadVK*max(slTgo, slTermTauV)).
        }
        set slBInit to true.
        set slCmdDir to tAx.
        set slCmdTip to v(0,0,0).
        if slPhase <> "FLIP" {
            set slHPhase to "GO".
            set slGoT0 to time:seconds.
            set slGoTan to vxcl(upV, tAx)/max(0.1, vdot(tAx, upV)).     // tan(tilt) of the thrust at the handover
            if slGoTan:mag > tan(slTiltMax) set slGoTan to slGoTan:normalized*tan(slTiltMax).
            slLogEv("GO: hold tilt " + round(arctan(slGoTan:mag), 1) + " deg").
        }
    } else set slTgo to slTgo - dt.
    if not slTerminal set slTCatch to max(0, slTgo) + tSegFull.
    if slPhase = "BURN" and slTgo < slTermTauV {
        set slTerminal to true.
        set slPhase to "TERM".
        if gateH > 0 set slHT to slHT + vSinkG*max(0, slTgo).            // reference point on the gate-speed line, reaches the gate at tgo
    }
    local tau is max(slTgo, slTermTauV).

    // --- vertical: Klumpp / terminal PD ---
    local aV is v(0,0,0).
    if slTerminal set aV to upV*aRefZ - 12*(rel - rT)/tau^2 - 6*(vel - vT)/tau.
    else          set aV to upV*aRefZ + 12*(rT - rel)/tau^2 - 6*(vel + vT)/tau.   // Apollo: a = aT - 6(vT + v)/T + 12(rT - r)/T²
    // --- horizontal ---
    local hRel  is vxcl(upV, rel).
    local hVel  is vxcl(upV, vel).
    local hBrk  is slHBrakeK*gMag*tan(slTiltMin).                       // [m/s²] braking accel aB
    // [m/s²] vertical thrust accel that will be flown: what the vertical law asks, within the throttle floor and aMax (as the limits below)
    // (Dec-18 RSS: law 11-13.6 m/s², flown 19.4 = 0.38·aMax with 3 engines - the GO plan saw 45% too little push from the held 33° and kept it;
    //  at the TERM switch the law asked -65 -> aZPlan = g -> braking tilt 25°, the prediction saw half the push)
    local aZPlan is min(aMax, max(ThrottleMin*aMax, vdot(aV, upV) + gMag - vdot(dVec, upV))).
    local brkTilt is arctan(hBrk/aZPlan).                                 // [deg] braking tilt
    local brkTRet is max(0.5, brkTilt/slBrkWRet).                         // [s]   back to vertical: decel ramps aB -> 0
    // near-arms schedules (tilt cone, command shaping) on the height above the end height: dz is to the moving reference in TERM (~0 from the gate down)
    local hEnd is max(0, vdot(rel, upV) - slEndHeight).                   // [m]
    local nearFrac is min(1, hEnd/(slTiltH*ShipHeight)).                  // [-] 0 at the end height, 1 from slTiltH ShipHeights up
    local slewRate is slSlewW + (slSlewWHi - slSlewW)*nearFrac.           // [deg/s]  command shaping rate ...
    local slewAcc  is slSlewA + (slSlewAHi - slSlewA)*nearFrac.           // [deg/s²] ... and accel
    // nose rate after the flip: what the shaped command allows; the GO plan, the BRK prediction, the curve lag and the tilt cap all use it
    local brkW is min(slBrkWLag, slewRate).                               // [deg/s]
    if slBrkSlow set brkW to min(brkW, slBrkW).
    set slHVDes to v(0,0,0).
    set slBrkPipe to v(0,0,0).
    set slHFF to v(0,0,0).
    set slHLook to 0.
    set slHTauVUse to slHTauV.
    local aCmd is upV*vdot(aV, upV).
    // GO: keep the handover tilt until the vertical ship would stop at the aim point: slGoPast closer to the tower than the catch point (static).
    // 1-D along the fixed flip plane (direction of travel); the current position only enters through the prediction, not through the axis.
    // Decided before the BRK law, so the switch tick already flies BRK.
    if slHPhase = "GO" {
        local goOn is false.
        local goAtAim is false.                                            // GO ends because the stop reached the aim point (nominal)
        local goAx is slFlipHDir.                                          // fixed axis: + = direction of travel at the flip
        local goTow is vxcl(upV, landingzone:position - tgt).              // catch point -> tower
        if goTow:mag > 0.1 set goTow to goTow:normalized.
        else set goTow to goAx.
        local goAim is vdot(goTow, goAx)*slGoPast.                         // [m] aim point along the axis, relative to the catch point
        local goSwing is vxcl(upV, ship:position - slRefPoint())*slBrkSwingK.       // nose comes forward by this when vertical
        if not slTerminal {
            // state of the vertical ship (CoM) as it is: the simulation below has the attitude lag itself (no lead / look-ahead)
            local goX is vdot(vxcl(upV, slRefPoint() - tgt) + goSwing, goAx).    // [m]   rel. to the catch point
            local goV is vdot(vxcl(upV, velocity:surface), goAx).                // [m/s]
            local goPhi is arctan2(vdot(facing:forevector, goAx), max(0.01, vdot(facing:forevector, upV))).   // [deg] nose, + = pushes along +goAx
            // frame: + = toward the aim. Past the aim it flips: the same held tilt now pushes back (go past and come back)
            local goDir is 1.
            if goAim < goX set goDir to -1.
            if goDir < 0 and not slGoRet {
                set slGoRet to true.
                slLogEv("GO: past the aim, the held tilt brings it back").
            }
            local goWay is abs(goAim - goX).                                    // [m]
            local goFPhi is goPhi*goDir.                                         // [deg] + = pushes toward the aim
            local goSlow is goFPhi < 0.                                          // braking tilt: the turn stays on its side (slow tilt-over) ...
            local goW is brkW.                                                   // ... otherwise it goes through vertical at the nose rate
            if goSlow set goW to min(brkW, slBrkW).
            // where it ends (vertical, v = 0) if the turn to the braking tilt starts now (Dec-18 Stock: the 19° nose + gimbal kick added 9-11 m/s after the
            // switch; the old plan took the commanded tilt and switched 0.5 s too late, the aft hit the arm connection)
            if now >= slGoSimNext or goDir <> slGoSimDir {
                set slGoSimNext to now + slGoSimDt.
                set slGoSimDir to goDir.
                set slGoSimD to slGoSimEnd(goV*goDir, goFPhi, aZPlan, hBrk, brkTilt, goW, slBrkTDelay, slBrkKickK, brkTRet).
            }
            set slGoErr to slGoSimD - goWay.                                     // [m] + = would end beyond the aim
            if goFPhi > 0 set goOn to slGoSimD < goWay.                          // pushing toward the aim (also on the way back): keep until turning now ends at the aim
            else set goOn to slGoSimD > goWay.                                   // braking: keep the stronger tilt until releasing now ends at the aim
            set goAtAim to goSlow.
            if now < slGoT0 + slGoTMin and goFPhi < 0 set goOn to true.        // braking: the vertical accel is still settling right after the flip (Dec-18: aZ 30 -> 20 m/s² in 0.3 s);
                                                                                 // pushing (already past the aim) must not be held longer (Dec-18 v29: 0.4 s cost ~3 m)
            if slGoSimT > slTCatch + slTermTauV set goOn to false.              // needs all the time left to the end height
            if goWay < 0.1 set goOn to false.
        }
        if goOn set aCmd to aCmd + slGoTan*aZPlan.                            // (the limits hold the tilt itself: aH = slGoTan·aZ)
        else {
            set slHPhase to "BRK".
            set slBrkSlow to goAtAim.                                     // stopped / out of time / TERM: no slow tilt-over (Dec-17 Stock: 8°/s from -23° to +6° took 4 s, vx ran to -12 m/s)
            if goAtAim set brkW to min(brkW, slBrkW).
            local goHow is "fast".
            if goAtAim set goHow to "slow tilt-over".
            slLogEv("GO -> BRK (" + goHow + "): " + slLogState() + ", planned stop " + round(slGoErr, 1) + " m beyond the aim point (" + round(slGoPast, 1) + " m toward the tower), aB " + round(hBrk, 2) + " m/s² (tilt " + round(brkTilt, 1) + " deg, back up in " + round(brkTRet, 1) + " s)").
        }
    }
    if slPhase = "FLIP" {
        // FLIP: braking curve to where the ship will be when the nose arrives: v = min(sqrt(2·aB·d), d/slHTauP), accel = (v - v_now)/slHTauV
        local hAway is min(1, max(0, vdot(hVel, hRel)/slHAwayRef)).      // 0: closing in, 1: moving away
        set slHLook to slHLag + (slHLagAway - slHLag)*hAway + slFlipTA.    // (past the tower + moving away -> more back-tilt)
        local hPred is hRel + hVel*slHLook.
        local hBrkFlip is slHBrakeK*gMag*tan(slFlipTiltB).
        if hPred:mag > 0.001 set slHVDes to -hPred:normalized*min(sqrt(2*hBrkFlip*hPred:mag), hPred:mag/slHTauP).
        set aCmd to aCmd + (slHVDes - hVel)/slHTauVUse.
    }
    else if slHPhase = "BRK" {
        // BRK: speed loop on the state once the nose is back up and not turning, if the command went vertical now (unleaded: the nose state is the lead).
        // Nose: keeps turning at its rate (runs out over slBrkTDelay, unless already turning back up), then back up at brkW.
        // Gimbal kick: thrust tip = nose tip - slBrkKickK·tip'' -> over the way back ∫ = slBrkKickK·tip'.
        // (Dec-18 Stock v30: the lead took the start kick of the thrust for 0.5 s and the pipe added it again: 10-13 m/s predicted, 4-9 m/s came,
        //  the command went +13..+15° with the ship already past the aim, and the 2 s away look-ahead asked 15 m/s back from 16 m)
        // (Dec-18 Stock v29: tauV 1.2-1.9 s against 1-1.7 s thrust lag: growing 5 s swing -> tauV at least slBrkTauVMin)
        set slHTauVUse to max(slHTauV, slBrkTauVMin).
        local hRelNow is vxcl(upV, slRefPoint() - tgt).
        local hVelNow is vxcl(upV, velocity:surface).
        local prTip is vxcl(upV, facing:forevector)/max(0.1, vdot(facing:forevector, upV)).   // [-]   nose tip now
        local prWt is brkW*constant:degtorad.                                                  // [1/s] tip rate back up
        local prBack is 0.                                                                     // [-]   0..1 already turning back up
        if prTip:mag > 0.001 set prBack to min(1, max(0, -vdot(slNoseTipRate, prTip:normalized)/prWt)).
        local prTD is slBrkTDelay*(1 - prBack).                                                // [s]   start delay left
        local prTip1 is prTip + slNoseTipRate*(prTD/2).                                        // [-]   tip when the turn back up starts
        local prArea is (prTip + prTip1)*(prTD/2) + prTip1*(prTip1:mag/(2*prWt)).              // [s]   ∫ tip dt until vertical
        set slBrkPipe to aZPlan*(prArea + slNoseTipRate*slBrkKickK).                           // [m/s]
        local prT is prTD + prTip1:mag/prWt.                                                   // [s]   until vertical
        local hVelLoop is hVelNow + slBrkPipe.                                                 // [m/s] speed once vertical
        // the nose (flap) point comes forward by L·sin(tilt) while the ship gets back to vertical
        set slBrkVertPos to hRelNow + hVelNow*prT + slBrkPipe*(prT/2) + vxcl(upV, ship:position - slRefPoint())*slBrkSwingK.
        // braking curve from vertical at rest: start delay + turn to the braking tilt, brake at aB, decel ramps to 0 back up
        local brkTLag is slBrkTDelay + brkTilt/brkW.                                           // [s]
        set slBrkLag to brkTLag.
        if slBrkVertPos:mag > 0.001 {
            local brkLos is -slBrkVertPos:normalized.
            local brkVCurve is slBrkVLag(slBrkVertPos:mag, hBrk, brkTRet, brkTLag).            // [m/s]
            local brkVLin is slBrkVertPos:mag/slBrkTauEnd.                                     // [m/s]
            set slHVDes to brkLos*min(brkVCurve, brkVLin).
            // feedforward along the curve: d/dt vDes = -los·(dV/dd)·closing; curve d = V·tLag + V²/(2aB) + aB·tr²/24 -> dV/dd = 1/(tLag + V/aB).
            // Only while closing in (moving away the wanted speed grows: no push from that)
            local brkSlope is 1/slBrkTauEnd.                                                   // [1/s]
            if brkVCurve < brkVLin set brkSlope to 1/(brkTLag + brkVCurve/hBrk).
            set slHFF to -brkLos*brkSlope*max(0, vdot(hVelLoop, brkLos)).
            if slHFF:mag > slHFFMaxK*hBrk set slHFF to slHFF:normalized*slHFFMaxK*hBrk.
        }
        set aCmd to aCmd + (slHVDes - hVelLoop)/slHTauVUse + slHFF*slHFFK.
    }
    local aThr is aCmd + upV*gMag - dVec.
    // 1st engine shutdown (3 -> 2) only if two engines can still stop the sink: 2/3·aMax·(1 - margin) - g > 1.3·S²/(2·dz)
    set slDropOk to slPhase <> "FLIP" and aMax*2/3*(1 - slThrMargin) - gMag > 1.2*sinkOver^2/(2*max(dz, 1)) + aRefZ.

    if slPhase = "BURN" and aThr:mag > (1 - slThrMargin)*aMax
        set slTgo to slSolveTgo(dz, S, (1 - slThrMargin)*aMax - gMag - aRefZ).

    // --- limits: vertical priority + tilt cone ---
    local tiltLim is slTiltMin + (slTiltMax - slTiltMin)*nearFrac.
    local aZ  is min(max(vdot(aThr, upV), ThrottleMin*aMax), aMax).
    local aH  is vxcl(upV, aThr).
    if slHPhase = "GO" set aH to slGoTan*aZ.                              // GO: the tilt itself is held
    local hMax is min(aZ*tan(tiltLim), sqrt(max(0, aMax^2 - aZ^2))).
    if slHPhase = "BRK" and not slArms {
        // BRK: only a tilt that can still be turned out and back up by the hold height (slBrkTDelay, then slBrkWLag), at least the braking tilt;
        // and at most slBrkHMaxK·aB (Dec-18 Stock v30: up to 42° commanded, the way back up alone added 15-17 m/s, it hit the arms at 14-21 m/s)
        local brkCapTilt is max(brkTilt, min(80, brkW*max(0, slTCatch - slBrkTDelay)/2)).   // [deg]
        local brkCapH is aZ*tan(brkCapTilt).                                                  // [m/s²]
        if slBrkHMaxK > 0 set brkCapH to min(brkCapH, max(hBrk, slBrkHMaxK*hBrk)).
        set hMax to min(hMax, brkCapH).
    }
    if aH:mag > hMax set aH to aH:normalized*hMax.
    set aThr to upV*aZ + aH.
    if slArms set aThr to upV*aZ.                                         // on the arms: no position guidance (the nose goal below)

    // --- thrust direction shaping (rate + accel limited): smooth attitude target -> less gimbal kick ---
    local thrDirCmd is aThr:normalized.
    if slArms {
        set slCmdDir to upV.
        set slCmdTip to v(0,0,0).
        set thrDirCmd to upV.
    }
    else if slPhase <> "FLIP" {
        // BRK: no faster than the nose the prediction uses (brkW: also the slow GO -> BRK tilt-over at slBrkW)
        // (Dec-18 Stock v30: command up to 38°/s at 80-100 m, the nose swung through at 22-25°/s)
        local slewRateUse is slewRate.                                      // [deg/s]
        if slHPhase = "BRK" set slewRateUse to brkW.
        local slewErr  is vang(slCmdDir, thrDirCmd).
        local slewTipDes is v(0,0,0).
        if slewErr > 0.01 set slewTipDes to vxcl(slCmdDir, thrDirCmd):normalized*min(slewRateUse, sqrt(2*slewAcc*slewErr)).
        local slewTipStep is slewTipDes - slCmdTip.
        if slewTipStep:mag > slewAcc*dt set slewTipStep to slewTipStep:normalized*slewAcc*dt.
        set slCmdTip to slCmdTip + slewTipStep.                             // [deg/s] speed of the direction tip
        set slCmdDir to (slCmdDir + slCmdTip*(dt*constant:degtorad)):normalized.
        set slCmdTip to vxcl(slCmdDir, slCmdTip).
        if slBrkSlow and vang(slCmdDir, thrDirCmd) < 1 set slBrkSlow to false.   // tilt-over done: normal slew from here (also back to vertical)
        set thrDirCmd to slCmdDir.
    }

    // --- thrust direction -> facing (engine-out offset) ---
    local fwdCmd is rotatefromto(tAx, facing:forevector) * thrDirCmd.
    if slTrimOn set fwdCmd to (thrDirCmd:normalized - slTrimVec):normalized.   // nose so that nose + measured trim = wanted thrust
    if slArms {
        // on the arms: 1) vertical  2) no rotation above slArmsW  3) least speed toward the arms (facing:topvector), the arms take the sideways rest
        local armsFw is facing:forevector.
        set slArmsRate to slArmsRate + (vxcl(upV, armsFw - slArmsLastFw)/dt - slArmsRate)*min(1, dt/slArmsTau).
        local armsGoal is upV.
        if trimEngOn > 0 {
            local armsAx is vxcl(upV, facing:topvector).
            if armsAx:mag > 0.1 {
                set armsAx to armsAx:normalized.
                local armsTilt is arctan(-vdot(velocity:surface, armsAx)/slArmsTauV/max(1, aZ)).   // [deg] tan(tilt) = a/aZ, a = -v_top/slArmsTauV
                set armsTilt to max(-slArmsTilt, min(slArmsTilt, armsTilt)).
                set armsGoal to (upV + armsAx*tan(armsTilt)):normalized.
            }
        }
        // shaped command: toward the goal at slArmsW at most (slerp step), and never more than slArmsW·slArmsTLook from the nose
        local armsStep is slArmsW*dt.
        local armsE is vang(slArmsDir, armsGoal).
        if armsE > armsStep set slArmsDir to (slArmsDir*sin(armsE - armsStep) + armsGoal*sin(armsStep))/sin(armsE).
        else set slArmsDir to armsGoal.
        local armsCone is slArmsW*slArmsTLook.
        local armsOff is vang(armsFw, slArmsDir).
        if armsOff > armsCone set slArmsDir to (armsFw*sin(armsOff - armsCone) + slArmsDir*sin(armsCone))/sin(armsOff).
        set slArmsDir to slArmsDir:normalized.
        // rate above slArmsW: lead against it (error seen by the steering = e + slArmsKd·(w - slArmsW))
        local armsWMax is slArmsW*constant:degtorad.                    // [rad/s] tip rate
        local armsLead is v(0,0,0).
        if slArmsRate:mag > armsWMax set armsLead to slArmsRate:normalized*(slArmsRate:mag - armsWMax)*slArmsKd.
        if armsLead:mag > sin(slArmsDMax) set armsLead to armsLead:normalized*sin(slArmsDMax).
        set fwdCmd to (slArmsDir - armsLead):normalized.
    }
    set slArmsLastFw to facing:forevector.
    if TargetOLM and RadarAlt < 4*ShipHeight and not (LandSomewhereElse) and Vessel(TargetOLM):distance < 2000 and vAng(facing:forevector, up:vector) < 10 {
        if PadB set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Nose:position).
        else set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Nose:position).
        if vAng(RollVector, TowerHeadingVector) < 120 set RollVector to -TowerHeadingVector.
        set slSteer to lookDirUp(fwdCmd, RollVector).
    } else 
        set slSteer to lookDirUp(fwdCmd, facing:topvector).

    // --- FLIP: raw pitch, time-optimal with braking ---
    if slPhase = "FLIP" {
        local fwd  is facing:forevector.
        local tgtP is vxcl(facing:starvector, fwdCmd).
        local e    is vang(fwd, tgtP).                                      // [deg] + = target toward topvector
        if vdot(tgtP, facing:topvector) < 0 set e to -e.
        set slFlipE to e.
        if slLastE < -900 set slLastE to e.
        local cgQ    is vdot(fwd - slLastFw, facing:topvector)*57.2958/dt.    // [deg/s] body pitch rate, + = nose toward topvector
        local cgR    is vdot(fwd - slLastFw, facing:starvector)*57.2958/dt.   // [deg/s] body yaw rate, + = nose toward starvector
        set slLastFw to fwd.
        set slQ  to slQ + (cgQ - slQ)*min(1, dt/0.1).
        local wT is (e - slLastE)/dt + cgQ.                                   // [deg/s] how fast the target itself moves
        set slLastE to e.
        set slWT to slWT + (max(-20, min(20, wT)) - slWT)*min(1, dt/0.3).
        local wtUse is slWT.
        if slWT*e < 0 set wtUse to 0.                                       // target coming toward the nose: don't plan on it continuing (it follows our own braking: Dec-14 stopped at 18° / 10°/s and had to speed up again)
        set slW  to slQ - wtUse.                                            // [deg/s] closing rate, + = toward +e
        local sE is 1.
        if e < 0 set sE to -1.
        local eL is abs(e).
        if slW*sE > 0 set eL to max(0, abs(e) - abs(slW)*slFlipLead).       // brake earlier by the response lag
        local flipAlphaU is slFlipAlpha.
        if slFlipThrAuto set flipAlphaU to slFlipAlpha*min(1, slFlipAeroA + (1 - slFlipAeroA)*slThrot/slFlipThrRef).   // less thrust = less gimbal torque
        // authority from the ship itself: pitch accel per unit input while the input is large (ratio to the model, filtered + bounded)
        if abs(slFlipUPrev) > 0.7 {
            local flipARaw is ((slQ - slFlipQPrev)/dt)/(slFlipUPrev*flipAlphaU).
            set slFlipARatio to slFlipARatio + (min(2.5, max(0.3, flipARaw)) - slFlipARatio)*min(1, dt/slFlipAdTau).
        }
        set slFlipQPrev to slQ.
        set flipAlphaU to flipAlphaU*min(slFlipAdHi, max(slFlipAdLo, slFlipARatio)).
        local wRef is sE*min(slFlipWMax, sqrt(2*slFlipKA*flipAlphaU*eL)).           // [deg/s] signed: also brings it back after an overshoot
        local flipPitchIn is min(1, max(-1, slFlipKw*(wRef - slW))).
        set slFlipGimbK to slFlipGimbScale(slThrot).
        set ship:control:pitch to slFlipSign*flipPitchIn*slFlipGimbK.          // same gimbal deflection as the tuned ship (slFlipUPrev stays unscaled:
                                                                             // the authority measurement then sees the tuned authority, flipAR ≈ 0.85)
        set slFlipUPrev to flipPitchIn.
        set slFlipTA to min(slFlipPredMax, abs(e)/max(abs(slW), slFlipPredWMin)).   // [s] time the nose still needs
        // yaw: keep the nose on the target out of the flip plane (Dec-14: free yaw drifted to 7° sideways, the burn started pushing the wrong way)
        set slFlipEY to arcsin(min(1, max(-1, vdot(fwdCmd:normalized, facing:starvector)))).   // [deg] + = target toward starvector
        set slQY to slQY + (cgR - slQY)*min(1, dt/0.1).
        local wRefY is min(slFlipYawW, max(-slFlipYawW, slFlipEY/slFlipYawT)).
        set ship:control:yaw to slFlipYawSign*min(1, max(-1, slFlipKw*(wRefY - slQY))).
        // roll: keep the flip plane (starvector perpendicular to it)
        local rollRef is vxcl(fwd, slFlipStarRef).
        if rollRef:mag > 0.2 set slFlipER to arctan2(vdot(rollRef, facing:topvector), vdot(rollRef, facing:starvector)).   // [deg] + = wanted starvector toward topvector
        local cgRoll is vdot(facing:starvector - slLastStar, facing:topvector)*57.2958/dt.   // [deg/s] + = starvector turning toward topvector
        set slLastStar to facing:starvector.
        set slQR to slQR + (cgRoll - slQR)*min(1, dt/0.1).
        local wRefR is min(slFlipRollW, max(-slFlipRollW, slFlipER/slFlipRollT)).
        set ship:control:roll to slFlipRollSign*min(1, max(-1, slFlipKr*(wRefR - slQR))).
        if slGimbAuto {                                                      // gimbal reading should follow our pitch command
            for gimbEng in SLEngines {
                if gimbEng:hassuffix("hasgimbal") { if gimbEng:hasgimbal and gimbEng:thrust > 0.1 set slGimbCorr to slGimbCorr + gimbEng:gimbal:pitchangle*ship:control:pitch*dt. }
            }
        }
        if slFlipThrAuto {
            for flipEng in SLEngines { if flipEng:hassuffix("availablethrust") set slFlipEngF to max(slFlipEngF, flipEng:availablethrust). }
            local flipAccPred is aMax.
            local flipStagTime is 0.9.
            if (defined staggerDelay) set flipStagTime to staggerDelay.
            if now < slFlipT0 + flipStagTime + 0.3 set flipAccPred to max(aMax, slFlipEngF*SLEngines:length/max(ship:mass, 0.001)).   // engines still coming up
            set slFlipCap to min(1, max(ThrottleMin, slFlipTWRMax*gMag/aMax)).                     // [-] throttle at the TWR cap
            local flipThrLo is min(max(ThrottleMin, slFlipThrMin), slFlipCap).
            if now >= slFlipNext {
                set slFlipNext to now + slFlipPlanDt.
                local flipRelHor is vxcl(upV, slRefPoint() - tgt).
                local flipVelSurf is velocity:surface.
                local flipPhi0 is arctan2(vdot(tAx, slFlipHDir), vdot(tAx, upV)).
                local flipPhiF is arctan2(vdot(fwdCmd, slFlipHDir), vdot(fwdCmd, upV)).
                local flipDragMeas is max(0.5, vdot(slFromSurf(slDist), -flipVelSurf:normalized)).
                set slFlipU to slFlipPlan(abs(e), slW*sE, flipPhi0, flipPhiF, vdot(flipRelHor, slFlipHDir), dz, vdot(flipVelSurf, slFlipHDir), vdot(flipVelSurf, upV), flipAccPred, flipDragMeas, flipThrLo, slFlipCap).
            }
            local flipAlphaNeed is 0.                                                // authority: brake the closing rate down to the hand-over rate by the target
            if slW*sE > 0 set flipAlphaNeed to max(0, slW^2 - slHandRate^2)/(2*max(3, abs(e)))/slFlipKA.
            else if abs(slW) > slHandRate set flipAlphaNeed to slW^2/(2*5)/slFlipKA.     // turning away from the target: stop within ~5° (Dec-14: throttle 0.45 at 37°/s away -> 2.5 s to stop, nose swung to +27°)
            local flipThrAuth is min(slFlipCap, slFlipThrRef*(flipAlphaNeed/slFlipAlpha - slFlipAeroA)/(1 - slFlipAeroA)).   // authority stays below the TWR cap
            local flipThrCmd is min(1, max(flipThrLo, max(slFlipU, flipThrAuth))).
            local flipSinkLo is sqrt(2*max(0, aMax*min(1, ThrottleMin + slFlipBurnMarg) - gMag)*max(1, dz)).
            if sinkOver < flipSinkLo set flipThrCmd to max(flipThrLo, min(flipThrCmd, flipThrAuth)).   // already slower than the burn can use: no extra braking (but keep the pitch authority)
            set slThrot to slThrot + max(-slThrRate*dt, min(slThrRate*dt, flipThrCmd - slThrot)).
        }
        else set slThrot to slFlipThr.

        if (abs(e) < slHandAng and min(abs(slW), abs(slQ)) < slHandRate) or now > slFlipT0 + slFlipTMax {   // on target and not turning: SteeringManager follows a moving target
            set ship:control:neutralize to true.
            if slGimbAuto and abs(slGimbCorr) > 0.05 {
                if slGimbCorr > 0 set slGimbSign to 1.
                else set slGimbSign to -1.
            }
            set slPhase to "BURN".
            set slBInit to false.  
            set slHT to slEndHeight + max(0, slGateH).                        // the burn ends at the gate
            lock steering to slSteer.
        }
    } else {
        local thrRaw is min(1, max(ThrottleMin, aThr:mag/aMax)).
        set slThrot to slThrot + max(-slThrRate*dt, min(slThrRate*dt, thrRaw - slThrot)).
    }

    local aThrExp is tAx * slThrot * aMax.
    set slLastThrAcc to slToSurf(aThrExp).
    local aThrLead is aThrExp.
    if slPhase <> "FLIP" set aThrLead to slCmdDir*slThrot*aMax.         // after the flip only the vertical lead is used (GO and BRK work unleaded)
    set slLastAtot   to slToSurf(aThrLead + upV*(-gMag) + dVec).
    slLogWatch().
    slLogRow(dz, vz, S, aCmd, aThr, hMax, tiltLim, aMax).

    // == Debug ==
    clearScreen.
    print "RadarAlt: " + round(RadarAlt,1).
    if slPhase = "FLIP" print "Flip rate / target rate: " + round(slQ,1) + " / " + round(slWT,1) + " deg/s".
    if slPhase = "FLIP" and slFlipThrAuto print "Flip throttle: " + round(slThrot,2) + " (plan " + round(slFlipU,2) + ", TWR cap " + round(slFlipCap,2) + ") | drift past tower " + round(slFlipXM) + " m".
    print "horizontal Distance: " + round(rel:mag).
    if slPhase <> "FLIP" print "Gimbal sign " + slGimbSign + " (flip check " + round(slGimbCorr,2) + ")".
    if slPhase <> "FLIP" print "Gimbal thrust offset: " + round(vang(slThrActual, facing:forevector),1) + " deg | shaping lag " + round(vang(slCmdDir, aThr),1) + " deg | tgo " + round(slTgo,1) + " s".
    if slDebugDraw {
        set slDrawThr to vecDraw(v(0,0,0), slCmdDir*ShipHeight, green, "thrust cmd", 1, true, 0.2).
        set slDrawAct to vecDraw(v(0,0,0), slThrActual:normalized*ShipHeight, yellow, "thrust incl. gimbal", 1, true, 0.2).
    }
    //set slDrawThr to vecDraw(v(0,0,0), aThr:normalized*ShipHeight, green, "aThr " + slPhase, 1, true, 0.2).
    //set slDrawAx  to vecDraw(v(0,0,0), tAx*ShipHeight, red, "thrust axis", 1, true, 0.2).
}


function LandingThrottle {
    set minDecel to max(min((Planet1G - 0.08) / (max(ship:availablethrust, 0.000001) / ship:mass * 1/max(min(1,0.5*5/(-verticalSpeed)),cos(vang(-velocity:surface, up:vector)))),0.6), 0.2) - 0.01.
    if verticalSpeed < 3*CatchVS and Hover {
        set Hover to false.
    }
    if verticalSpeed < 8*CatchVS and Slow {
        set Slow to false.
    }
    if verticalspeed > CatchVS or Hover {
        set Hover to true.
        return minDecel.
    }
    set maxDecel to max(ship:availablethrust, 0.000001) / ship:mass - Planet1G.
    if RadarRatio < 1 {
        set DesiredDecel to 0.53/Scale * maxDecel.
        set stopTime to airspeed / DesiredDecel.
        set stopDist to 0.5 * airspeed * stopTime.
    } else {
        set DesiredDecel to 0.65/Scale * maxDecel.
        set stopTime1 to (airspeed-5) / DesiredDecel.
        set stopDist1 to 0.5 * (airspeed+5) * stopTime1.
        set stopTime2 to min(airspeed,5) / (0.53/Scale * maxDecel).
        set stopDist2 to 0.5 * min(airspeed,5) * stopTime2.
        set stopTime to stopTime1+stopTime2.
        set stopDist to stopDist1+stopDist2.
    }
    
    if not (TargetOLM = "False") {
        set landingRatio to stopDist / (RadarAlt - 0.5*Scale).
    }
    else {
        set landingRatio to stopDist / RadarAlt.
    }

    if ship:body:atm:sealevelpressure > 0.5 {
        set calcThr to max(max(min((landingRatio * (DesiredDecel + Planet1G)) / maxDecel, maxG * Planet1G / maxDecel), minDecel), ThrottleMin).
        if verticalSpeed < 0 {}
        else return calcThr * min((verticalSpeed/12)^0.8,1).
    }
    else {
        if not (CancelVelocityHasFinished) {
            set calcThr to max(CancelDist / (vxcl(up:vector, ship:position - landingzone:position):mag - 200) * CancelDist / (vxcl(up:vector, ship:position - landingzone:position):mag - 200) * 0.825 * maxDecel / maxDecel, ThrottleMin).
        }
        else {
            set calcThr to  max(max(min((landingRatio * (DesiredDecel + Planet1G)) / maxDecel, maxG * Planet1G / maxDecel), minDecel), 0.5 * ThrottleMin).
        }
    }
    if airspeed < 55 and airspeed > 40 set calcThr to calcThr + 0.01*(55-airspeed).
    //if RadarRatio < 0.75 and RadarRatio > 0.24 set calcThr to calcThr + 0.02*(airspeed-5).
    return calcThr * max(0.75,min(abs(-verticalSpeed/8)^0.8,1)) * 1/max(min(1, 0.5*5/(-verticalSpeed) ), cos(vang(-velocity:surface, up:vector))). 
}



function LandingVector {
    if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
    if addons:tr:hasimpact {
        set LngLatErrorList to LngLatError().
        set LngError to vdot(LandingForwardDirection, ErrorVector).
        set LatError to vdot(LandingLateralDirection, ErrorVector).
        if twoSL set _2SL to vAng(up:vector, ship:position + facing:topvector:normalized*0.5*Scale/1.6 + up:vector:normalized*(SLEngines[0]:position - ship:position):mag).
        else set _2SL to 0.
        if oneSL set _1SL to -vAng(up:vector, ship:position + facing:starvector:normalized*0.8675*Scale/1.6 + up:vector:normalized*(SLEngines[0]:position - ship:position):mag).
        else set _1SL to 0.

        if ship:body:atm:sealevelpressure > 0.5 {
            rcs off.
            if ErrorVector:mag > max(min(RadarAlt / 20, 10), min(RadarAlt / 2, 10)) {
                set ErrorVector to ErrorVector:normalized * max(min(RadarAlt / 20, 10), min(RadarAlt / 2, 10)).
            }
        }
        if ship:body:atm:sealevelpressure < 0.5 {
            rcs on.
            if ErrorVector:mag > min(RadarAlt / 5, 7.5) {
                set ErrorVector to ErrorVector:normalized * min(max(RadarAlt / 5, 1), 7.5).
            }
        }
        set RadarRatio to max(0.02,RadarAlt/ShipHeight).

        if time:seconds < LandingFlipStart + LandingFlipTime {
            if LandSomewhereElse {
                set result to (angleaxis((min(time:seconds - LandingFlipStart, LandingFlipTime) / (LandingFlipTime)) * -FlipAngle, LandingLateralDirection) * LandingForwardDirection:direction):vector.
            }
            else {
                set result to (angleaxis((min(time:seconds - LandingFlipStart, LandingFlipTime) / (LandingFlipTime)) * -FlipAngle, LandingLateralDirection) * LandingForwardDirection:direction):vector.
            }
        }
        else {
            if LandSomewhereElse {
                set DesiredDecel to maxDecel.
                if ship:body:atm:sealevelpressure > 0.5 {
                    if ErrorVector:MAG < (RadarAlt + 10) and abs(LngError) < 15 and abs(LatError) < 15 and RadarAlt > 150 and LandSomewhereElse {
                        set LandSomewhereElse to false.
                        set message1:text to "<b>Target Re-acquired..</b>".
                        SetRadarAltitude().
                        LogToFile("Re-acquired Target").
                    }
                }
                if ship:body:atm:sealevelpressure < 0.5 {
                    if ErrorVector:MAG < 2 * RadarAlt {
                        set LandSomewhereElse to false.
                        set message1:text to "<b>Target Re-acquired..</b>".
                        SetRadarAltitude().
                        LogToFile("Re-acquired Target").
                    }
                }
                if verticalspeed < -30 {
                    set result to ((facing:forevector + 2 * up:vector - 0.01 * GSVec - 0.02 * ErrorVector) * angleAxis(_2SL,facing:starvector)) * angleAxis(_1SL,facing:topvector).
                }
                else if RadarAlt > 16*Scale {
                    set result to ((facing:forevector + 2 * up:vector - 0.02 * GSVec - 0.006 * ErrorVector) * angleAxis(_2SL,facing:starvector)) * angleAxis(_1SL,facing:topvector).
                }
                else set result to 0.4*facing:forevector + 2 * up:vector - 0.03 * GSVec.
                if RadarAlt < 5 set result to result + 2*up:vector.
                set message1:text to "<b>Landing Off-Target..</b>".
                if ErrorVector:MAG < 10000 {
                    set message2:text to "<b>Target Error:</b>                " + round(LngError) + "m " + round(LatError) + "m".
                }
                else {
                    set message2:text to "<b>Target Error:</b>               " + round(ErrorVector:MAG / 1000, 2) + "km".
                }
                set message1:style:textcolor to yellow.
                set message2:style:textcolor to yellow.
                set message3:style:textcolor to yellow.
            }
            else {
                if ship:body:atm:sealevelpressure > 0.5 {
                    //Position Vectors
                    if TargetOLM and altitude < 1000 if Vessel(TargetOLM):distance < 2000 {
                        if PadB set TowerRotationVector to vCrs(vxcl(up:vector, Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Mount 2")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Tower 2")[0]:position),up:vector).
                        else set TowerRotationVector to vCrs(vxcl(up:vector, Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Mount")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position),up:vector).
                    } 
                    else set TowerRotationVector to vCrs(up:vector, north:vector).
                    if not TargetOLM set MZHeight to 0.8*ShipHeight.
                    if addons:tr:hasimpact set myFuturePos to addons:tr:impactpos:position + MZHeight*(Nose:position-addons:tr:impactpos:position + velocity:surface/9.81):normalized.
                    set PredictGSVec to GSVec + vxcl((up:vector* angleAxis(_2SL,facing:starvector)) * angleAxis(_1SL,-facing:topvector), facing:forevector):normalized*vAng((up:vector* angleAxis(_2SL,facing:starvector)) * angleAxis(_1SL,facing:topvector), facing:forevector)*(ActiveSL*1.5)/(Scale*2.4).
                    set PredictGSVec to PredictGSVec * 0.32/max(0.32,angularVel:mag).
                    set TargetPos to ((landingzone:position + MZHeight*up:vector) - (TowerHeadingVector*angleAxis(8.5,up:vector)):normalized * 1.2*(Scale^1.2)).
                    set PositionCorrection to vxcl(up:vector, TargetPos - Nose:position).
                    if not twoSL {
                        set PredictErrVec to TargetPos - myFuturePos.
                        set GoDownFactor to 5 * min(1,vAng(vxcl(up:vector, facing:topvector), PredictErrVec)/90).
                        if PredictErrVec:mag < 1*Scale set GoDownFactor to 6.
                        set PredictGSVec to PredictGSVec - vxcl(up:vector, facing:topvector)*GoDownFactor.
                    }
                    set TgtErrorVector to TargetPos - myFuturePos - PredictGSVec.
                    set tgtError to TgtErrorVector:mag^1.2.
                    set TgtErrorStrength to max(2*Scale,tgtError)/(2*Scale) * max(1, 1/max(0.5,abs(RadarRatio-1.5))).

                    set collisionAvoider to min(1,vAng(TgtErrorVector,TowerHeadingVector)/80)^2.

                    //Guidance
                    set LndGuidVec to up:vector * ShipHeight/min(max(0.9,RadarRatio^0.7), 1) 
                        + TgtErrorVector:normalized * TgtErrorStrength * 1/max(0.7,collisionAvoider)
                        - GSVec * 0.2 * 1.4/max(0.5,RadarRatio) * max(0.7,collisionAvoider)/max(0.7,min(1,max(1.8*Scale,tgtError)/(1.8*Scale))) * min(6,max(2,GSVec:mag))/6
                        + PositionCorrection:normalized * min(2.6,TgtErrorStrength) * max(0.2,collisionAvoider) * 1/max(1,RadarRatio-4.5) * min(1,RadarRatio-0.6).
                    
                    if verticalSpeed < -42 and vxcl(TowerHeadingVector,TgtErrorVector):mag > (2.8125*Scale) set LndGuidVec to LndGuidVec + vxcl(TowerHeadingVector,TgtErrorVector):normalized * Scale/1.6 * abs(verticalSpeed)/90.
                    if vAng(LndGuidVec,up:vector) > 35 set LndGuidVec to LndGuidVec + up:vector * LndGuidVec:mag * (vAng(LndGuidVec,up:vector)-35)/5.

                    set LndSteerDamp to vAng(LndGuidVec,facing:forevector)/4 * (4*Scale)/max(0.3,TgtErrorVector:mag).
                    set result to result * 0.5 + facing:forevector * 0.5 + (LndGuidVec:normalized * angleAxis(_2SL,facing:starvector)) * angleAxis(_1SL,facing:topvector) + facing:forevector * LndsteerDamp/(LndGuidVec:mag*0.4).

                    ////Guidance
                    //set v1 to vecDraw(HeaderTank:position, TgtErrorVector:normalized * TgtErrorStrength, blue, "1",2,true,0.05).
                    //set v2 to vecDraw(HeaderTank:position, - GSVec * 0.2 * 0.75/max(0.4,RadarRatio), red, "2",2,true,0.05).
                    //set v3 to vecDraw(HeaderTank:position, PositionCorrection:normalized * min(3,TgtErrorStrength) * collisionAvoider, yellow, "3",2,true,0.05).
                    //set v1 to vecDraw(HeaderTank:position, LndGuidVec, green, "1",2,true,0.05).
                    //set vF to vecDraw(HeaderTank:position, result, white, "F",20,true,0.02).
                    ////Targets
                    //set vT to vecDraw(TargetPos, -TgtErrorVector, yellow, "T",1,true,0.1).
                    //set vT2 to vecDraw(TargetPos, -TargetPos+myFuturePos, blue, "T",1,true,0.1).
                    //set vT3 to vecDraw(myFuturePos, PredictGSVec, red, "T",1,true,0.1).
                }

                if ship:body:atm:sealevelpressure < 0.5 {
                    if not (CancelVelocityHasFinished) {
                        set result to -velocity:surface.
                    }
                    else if RadarAlt > 400 {
                        set result to ship:up:vector - 0.01 * vxcl(up:vector, velocity:surface) - 0.01 * ErrorVector.
                    }
                    else if verticalspeed < -5 and RadarAlt > 25 {
                        set result to ship:up:vector - 0.0125 * vxcl(up:vector, velocity:surface) - 0.0125 * ErrorVector.
                    }
                    else {
                        set result to ship:up:vector - 0.035 * vxcl(up:vector, velocity:surface).
                    }
                }
                set message2:text to "<b>Target Error:</b>                " + round(vdot(LandingForwardDirection, vxcl(up:vector, ship:position - landingzone:position))) + "m " + round(vdot(LandingLateralDirection, vxcl(up:vector, ship:position - landingzone:position))) + "m".
                set message1:style:textcolor to white.
                set message2:style:textcolor to white.
                set message3:style:textcolor to white.
            }
        }
        //set LdgVectorDraw to vecdraw(v(0, 0, 0), 2 * result, green, "Landing Vector", 20, true, 0.005, true, true).

        clearscreen.
        print "Radar Altitude: " + round(RadarAlt, 2).
        if ship:body:atm:sealevelpressure > 0.5 {
            print "Landing Ratio:  " + round(landingRatio, 2).
        }
        else {
            print "Landing Ratio:  " + round(CancelDist / vxcl(up:vector, ship:position - landingzone:position):mag, 2).
        }
        print "desired decel:  " + round(DesiredDecel, 2).
        print "max decel: " + round(maxDecel, 2) + "m/s2".
        print "Ship Rotation:  " + round(ShipRot, 1).
        print "Ship Mass: " + round(ship:mass, 3).
        print " ".
        print "clsPIDInput: " + round(tgtError,3).
        print "clsPID: " + round(TgtErrorStrength,3).
        print "AngularVel: " + round(AngularVel:mag,4).
        print "RadarRatio: " + round(RadarRatio,2).

        //if not maxDecel = 0 {
        //    print "current decel: " + round(throttle * maxDecel, 2) + "m/s2".
        //    print "vs: " + round(verticalspeed,2).
        //    print "close arms at: " + round((0.5 * DesiredDecel * 3 * 3), 2) + "m RA".
        //}
        set message3:text to "<b>Radar Altimeter:</b>        " + round(RadarAlt) + "m".
    }

    set ShipRot to GetShipRotation().

    wait 0.001.
    if TargetOLM and RadarAlt < 4*ShipHeight and not (LandSomewhereElse) and Vessel(TargetOLM):distance < 2000 and vAng(facing:forevector, up:vector) < 10 {
        if PadB set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Nose:position).
        else set RollVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Nose:position).
        return lookDirUp(result, RollVector).
    }
    else {
        return lookDirUp(result, -LandingForwardDirection).
    }
}



//----------------After Landing------------------//



            set runningprogram to "After Landing".
            rcs off.
            set ShutdownComplete to false.
            if fullAuto g:show().
            set ShutdownProcedureStart to time:seconds.
            LogToFile("Vehicle Touchdown, performing self-check").
            if not LandSomewhereElse and not (TargetOLM) {
                set message1:text to "<b><color=green>Successful Landing Confirmed!</color></b> (" + round((SLEngines[0]:position - landingzone:position):mag - 0.5) + "m)".
            }
            else if LandSomewhereElse {
                set message1:text to "<b>Successful Landing Confirmed!</b> (" + round((SLEngines[0]:position - landingzone:position):mag) + "m)".
                set message1:style:textcolor to yellow.
            }
            else {
                rcs off.
                set message1:text to "<b><color=green>Successful Landing Confirmed!</color></b>".
            }
            set message2:text to "<b>Performing Vehicle Self-Check..</b>".
            set message2:style:textcolor to white.
            set message3:style:textcolor to white.
            lock steering to lookdirup(ship:up:vector,ship:facing:topvector).
            lock throttle to 0.
            set ship:control:translation to v(0,0,0).
            SteeringManager:RESETTODEFAULT().
            ALflap:getmodule("ModuleSEPControlSurface"):DoAction("activate yaw control", true).
            ARflap:getmodule("ModuleSEPControlSurface"):DoAction("activate yaw control", true).
            set FWDFlapDefault to 60/(Scale^0.2).
            set AFTFlapDefault to 60*(Scale^0.2).
            set FlapsYawEngaged to true.
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            else 
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            }
            for eng in SLEngines {
                if eng:hassuffix("activate") {
                    eng:shutdown.
                    if eng:getmodule("ModuleSEPRaptor"):GetField("actuate out") = true
                        eng:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", false).
                    eng:getmodule("ModuleGimbal"):SetField("gimbal limit", 0).
                }
            }
            //if GEAR {
            //    Tank:getmodule("ModuleLevelingBase"):doaction("auto-level", true).
            //}

            if TargetOLM {
                if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") {
                    when time:seconds > ShutdownProcedureStart + 10 then {
                        sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,0.4," + round(0.3 * Scale,2) + ",false")).
                        sendMessage(Vessel(TargetOLM), ("MechazillaStabilizers," + maxstabengage)).
                    }
                    when time:seconds > ShutdownProcedureStart + 15 then {
                        sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,0.28," + round(0.3 * Scale, 2) + ",false")).
                    }
                    when time:seconds > ShutdownProcedureStart + 20 then {
                        sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,0.1," + round(0.3 * Scale, 2) + ",false")).
                        if PadB sendMessage(Vessel(TargetOLM), "MechazillaArms,9.8,10,90,false").
                        else sendMessage(Vessel(TargetOLM), "MechazillaArms,8.5,10,90,false").
                    }
                } 
                else {
                    when time:seconds > ShutdownProcedureStart + 10 then {
                        sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,0.4," + round(1.3 * Scale,2) + ",false")).
                        sendMessage(Vessel(TargetOLM), ("MechazillaStabilizers," + maxstabengage)).
                    }
                    when time:seconds > ShutdownProcedureStart + 15 then {
                        sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,0.28," + round(1.3 * Scale, 2) + ",false")).
                    }
                    when time:seconds > ShutdownProcedureStart + 20 then {
                        sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,0.1," + round(1.3 * Scale, 2) + ",false")).
                        if PadB sendMessage(Vessel(TargetOLM), "MechazillaArms,9.8,10,90,false").
                        else sendMessage(Vessel(TargetOLM), "MechazillaArms,8.5,10,90,false").
                    }
                }
            }

            until ShutdownComplete {
                set message3:text to "<b>Please Standby..</b> (" + round((ShutdownProcedureStart + 30) - time:seconds) + "s)".
                BackGroundUpdate().
                if time:seconds > ShutdownProcedureStart + 30 {
                    set ShutdownComplete to true.
                }
            }
            rcs off.
            sas on.
            unlock throttle.
            set ship:control:neutralize to true.
            unlock steering.
            if TargetOLM {
                setflaps(0, 0, 0, 0).
            }
            else {
                setflaps(80, 85, 1, 0).
            }
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
            else 
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 0).
            }
            set message1:text to "<b><color=green>Vehicle Self-Check OK!</color></b>".
            set message1:style:textcolor to white.
            set message2:text to "<b>Re-Entry & Land Program completed..</b>".
            set message3:text to "<b>Hatches may now be opened..</b>".
            set runningprogram to "None".
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            else
            Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
                sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
                sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
            }
            unlock steering.
            LogToFile("Self-Check Complete, Re-Entry & Land Program Complete.").
            set textbox:style:bg to "starship_img/starship_main_square_bg".
            wait 3.
            ClearInterfaceAndSteering().
            if TargetOLM and not (RSS) {
                //HUDTEXT("Loading current Ship quicksave for safe docking! (Avoid Kraken..)", 10, 2, 20, green, false).
                sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + (1 * Scale) + ",0.4")).
                wait 2.5.
                when kuniverse:canquicksave and KUniverse:activevessel = ship then {
                    //kuniverse:quicksave().
                    wait 0.1.
                    when kuniverse:canquicksave then {
                        //kuniverse:quickload().
                    }
                }
            }
        }
    }
    else if altitude > ship:body:atm:height {
        ClearInterfaceAndSteering().
    }.
}.
print "De-Orbit & Land Program Ended".
reboot.



//----------------Other Functions---------------------//


function LngLatError {
    if addons:tr:hasimpact {
        set ErrorVector to ADDONS:TR:IMPACTPOS:POSITION - landingzone:POSITION.

        if ship:body:atm:exists {
            set ApproachUPVector to landingzone:position - ship:body:position + 100*up:vector.

            if periapsis > 0 and vang(positionat(ship, time:seconds + eta:periapsis) - ship:body:position, ApproachUPVector) < 90 {
                set ApproachVector to vxcl(ApproachUPVector, velocityat(ship, time:seconds + eta:periapsis):surface):normalized - 0.1 * up:vector:normalized.
            }
            else if periapsis > 0 and vang(positionat(ship, time:seconds + eta:periapsis) - ship:body:position, ApproachUPVector) > 90 {
                set ApproachVector to -vxcl(ApproachUPVector, velocityat(ship, time:seconds + eta:periapsis):surface):normalized - 0.1 * up:vector:normalized.
            }
            else if RadarAlt < 10000 and ship:body:atm:sealevelpressure > 0.5 {
                set ApproachVector to vxcl(up:vector, facing:forevector):normalized.
            }
            else {
                set ApproachVector to vxcl(ApproachUPVector, velocityat(ship, time:seconds + addons:tr:TIMETILLIMPACT - 120):surface):normalized - 0.1 * up:vector:normalized.
            }
        }
        else {
            set ApproachUPVector to (landingzone:position - body:position):normalized.
            if ApproachVector = v(0,0,0) or not (CancelVelocityHasStarted) {
                set ApproachVector to vxcl(ApproachUPVector, velocityat(ship, time:seconds + addons:tr:TIMETILLIMPACT - 120):surface):normalized.
            }
            else if not (LandingFacingVector = v(0, 0, 0)) {
                set ApproachVector to LandingFacingVector.
            }
        }

        //print " ".
        //print "periapsis: " + round(periapsis/1000,3).
        //print "angle: " + round(vang(positionat(ship, time:seconds + eta:periapsis) - ship:body:position, ApproachUPVector),2).

        //clearvecdraws().

        //set ApproachVectorDraw to vecdraw(v(0, 0, 0), ApproachVector, green, "Approach Vector", 20, true, 0.005, true, true).
        //set ApproachSideVectorDraw to vecdraw(v(0, 0, 0), AngleAxis(-90, ApproachUPVector) * ApproachVector, cyan, "Approach Side Vector", 20, true, 0.005, true, true).
        //set SFCVectorDraw to vecdraw(v(0, 0, 0), 5*velocity:surface:normalized, white, "Velocity Vector", 20, true, 0.005, true, true).
        //set ApproachUPVectorDraw to vecdraw(v(0, 0, 0), 5*ApproachUPVector, Blue, "Approach UP Vector", 20, true, 0.005, true, true).
        //set ApproachRAWVectorDraw to vecdraw(v(0, 0, 0), velocityat(ship, time:seconds + addons:tr:TIMETILLIMPACT - 120):surface, Magenta, "Approach Raw Vector", 20, true, 0.005, true, true).

        //set LDGFacingVectorDraw to vecdraw(v(0, 0, 0), LandingFacingVector, red, "LandingFacingVector", 20, true, 0.005, true, true).
        //set ErrorVectorDraw to vecdraw(v(0, 0, 0), ErrorVector, yellow, "ErrorVector", 20, true, 0.005, true, true).
        //set CorrectedSFVVectorDraw to vecdraw(v(0, 0, 0), vxcl(ApproachUPVector, velocity:surface), cyan, "Corrected SFC", 20, true, 0.005, true, true).


        set lngresult to vdot(ApproachVector, ErrorVector).
        if vang(ApproachVector, velocity:surface) < 90 or (landingzone:position - ship:position):mag < 25000 {
            set latresult to vdot(AngleAxis(-90, ApproachUPVector) * ApproachVector, ErrorVector).
        }
        else {
            set latresult to 0.
        }
        set LatOffset to 0.

        if ship:body:atm:sealevelpressure > 0.5 {
            if TargetOLM {
                if STOCK {
                    if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") {
                        if RadarAlt > 6500 set LngLatOffset to -36.
                        else set LngLatOffset to -26 - vxcl(up:vector, velocity:surface):mag*0.75.
                    } else if ShipType:contains("Block1"){
                        if RadarAlt > 6000 set LngLatOffset to -30.
                        else set LngLatOffset to -20 - vxcl(up:vector, velocity:surface):mag*0.75.
                    } else if ShipType:contains("SN"){
                        if RadarAlt > 6000 set LngLatOffset to -34.
                        else set LngLatOffset to -27 - vxcl(up:vector, velocity:surface):mag*0.75.
                    } else {
                        if RadarAlt > 6500 set LngLatOffset to -32.
                        else set LngLatOffset to -24 - vxcl(up:vector, velocity:surface):mag*0.75.
                    }
                    set LatOffset to 5.
                }
                else if KSRSS {
                    if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") {
                        if RadarAlt > 6000 set LngLatOffset to -16.
                        else set LngLatOffset to -6 - vxcl(up:vector, velocity:surface):mag*0.7.
                    } else if ShipType:contains("Block1"){
                        if RadarAlt > 6000 set LngLatOffset to -22.
                        else set LngLatOffset to -12 - vxcl(up:vector, velocity:surface):mag*0.7.
                    } else if ShipType:contains("SN"){
                        if RadarAlt > 6500 set LngLatOffset to -36.
                        else set LngLatOffset to -28 - vxcl(up:vector, velocity:surface):mag*0.55.
                    } else {
                        if RadarAlt > 6000 set LngLatOffset to -22.
                        else set LngLatOffset to -15 - vxcl(up:vector, velocity:surface):mag*0.7.
                    }
                    set LatOffset to 5.
                }
                else {
                    if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") {
                        if RadarAlt > 6500 set LngLatOffset to -190.
                        else set LngLatOffset to -170 - vxcl(up:vector, velocity:surface):mag*0.95.
                    } else if ShipType:contains("Block1"){
                        if RadarAlt > 6500 set LngLatOffset to -185.
                        else set LngLatOffset to -170 - vxcl(up:vector, velocity:surface):mag*0.85.
                    } else if ShipType:contains("SN"){
                        if RadarAlt > 6500 set LngLatOffset to -170.
                        else set LngLatOffset to -160 - vxcl(up:vector, velocity:surface):mag*0.8.
                    } else {
                        if RadarAlt > 6500 set LngLatOffset to -190.
                        else set LngLatOffset to -175 - vxcl(up:vector, velocity:surface):mag*0.9.
                    }
                    set LatOffset to 12.
                }
            }
            else {
                if STOCK {
                    if ShipType:contains("SN") set LngLatOffset to -36.
                    else set LngLatOffset to -24.
                }
                else if KSRSS {
                    if ShipType:contains("SN") set LngLatOffset to -42.
                    else set LngLatOffset to -38.
                }
                else {
                    if ShipType:contains("SN") set LngLatOffset to -50.
                    else set LngLatOffset to -45.
                    
                    
                }
            }
            if ShipType = "Crew" {
                if STOCK {
                    set LngLatOffset to LngLatOffset - 8.
                }
                if KSRSS {
                    set LngLatOffset to LngLatOffset + 8.5.
                }
                else {
                    set LngLatOffset to LngLatOffset + 12.5.
                }
            }
        }
        else if ship:body:atm:sealevelpressure < 0.5 and ship:body:atm:exists {
            if RSS {
                set LngLatOffset to (ship:mass - 125) / 150 * 20000.
            }
            else if KSRSS {
                set LngLatOffset to ship:mass / 65 * 1000.
            }
            else {
                set LngLatOffset to ship:mass / 55 * 500.
            }
        }
        else {
            set LngLatOffset to 0.
        }

        set lngresult to lngresult - LngLatOffset.
        set latresult to latresult - LatOffset.

        //if LandSomewhereElse {
        //    set lngresult to 0.
        //    set latresult to 0.
        //}

        return list(lngresult, latresult).
    }
    else {
        return list(0, 0).
    }
}


function CalculateDeOrbitBurn {
    parameter x.
    set config:ipu to 2000.
    set idealLng to 0.
    set lngPredict to 9999.
    set AngleAccuracy to 10.
    
    if DynamicBanking and not PlotAoAset {
        set PlotAoA to PlotAoA + 2.8/(Scale^2.3) * (vAng(TowerHeadingVector, vxcl(up:vector, velocity:surface))/90)*1.1.
        SetPlanetData().
        set addons:tr:descentangles to DescentAngles.
        set PlotAoAset to true.
    }

    if kuniverse:timewarp:warp > 0 {
        set kuniverse:timewarp:warp to 0.
    }

    if ship:body:atm:exists {
        if RSS {
            if ship:body:atm:sealevelpressure > 0.5 {
                set DegreestoLDGzone to 110.
            }
            else {
                set DegreestoLDGzone to 100.
            }
        }
        else if not KSRSS {
            set DegreestoLDGzone to 95.
        } else {
            set DegreestoLDGzone to 90 * min(1.5,Altitude/75000).
        }
    }
    else if ship:body:radius > 199999 {
        set DegreestoLDGzone to 60.
    }
    else {
        set DegreestoLDGzone to 45.
    }
    if abs(ship:orbit:inclination) > 90 {
        set DegreestoLDGzone to -DegreestoLDGzone.
    }

    set idealLng to mod(landingzone:lng - DegreestoLDGzone, 360).
    if idealLng > 180 {
        set idealLng to idealLng - 360.
    }
    if idealLng < -180 {
        set idealLng to idealLng + 360.
    }

    until lngPredict > idealLng - 2 and lngPredict < idealLng + 2 {
        SendPing().

        set lngPredict to mod(body:geopositionof(positionat(ship, time:seconds + x)):lng - x / body:rotationperiod * 360, 360).
        if lngPredict > 180 {
            set lngPredict to lngPredict - 360.
        }
        if lngPredict < -180 {
            set lngPredict to lngPredict + 360.
        }

        set x to x + 10.
        if lngPredict > idealLng - 2 and lngPredict < idealLng + 2 {
            break.
        }
    }

    if ship:body:atm:exists {
        local LZPos to -angleaxis((x + DegreestoLDGzone / 360 * ship:orbit:period) / body:rotationperiod * 360, latlng(90,0):position - body:position) * (landingzone:position - body:position).

        local normalvec to normal(ship:orbit).
        local NormalVdot to vdot(normalvec, (ship:position - LZPos)).

        //clearvecdraws().
        //vecdraw(body:position, 1.25 * LZPos, white, "LZPos", 1, true).

        set message2:text to "<b>Day:  </b>" + round(x / body:rotationperiod) + " / 31     (" + round(100 * x / (body:rotationperiod * 31), 1) + "%)".

        if x > 31 * body:rotationperiod {
            return 0.
        }
        else if x < 120 {
            print "Progress: " + round(100 * x / (body:rotationperiod * 31), 1) + "%".
            print "looking 1 orbit further along..".
            return CalculateDeOrbitBurn(0.5 * ship:orbit:period - 120).
        }
        else if abs(NormalVdot) < LateralAcceptanceLimit {
            clearscreen.
            print "x: " + round(x).
            print "Progress: " + round(100 * x / (body:rotationperiod * 31), 1) + "%".
            //print "angle : " + round(VecAngle, 2).
            print "Lat. Error: " + abs(round(NormalVdot / 1000, 1)) + "km / " + (LateralAcceptanceLimit / 1000) + "km".
            return x.
        }
        else {
            print "x: " + round(x).
            print "Progress: " + round(100 * x / (body:rotationperiod * 31), 1) + "%".
            //print "angle : " + round(VecAngle, 2).
            print "Lat. Error: " + abs(round(NormalVdot / 1000, 1)) + "km / " + (LateralAcceptanceLimit / 1000) + "km".
            return CalculateDeOrbitBurn(x + ship:orbit:period).
        }
    }
    else {
        return x.
    }
}


function DeOrbitVelocity {
    set Error to 999999.
    set PrevError to Error.
    set message3:style:textcolor to white.
    set message2:text to "".
    if ship:body:atm:sealevelpressure > 0.5 {
        if RSS {
            set StartPoint to -altitude / 4000.
        }
        else if KSRSS {
            set StartPoint to -altitude / 1250.
        }
        else {
            set StartPoint to -altitude / 1000.
        }
    }
    else if ship:body:atm:sealevelpressure < 0.5 {
        if RSS {
            set StartPoint to -altitude / 2000.
        }
        else if KSRSS {
            set StartPoint to -altitude / 2000.
        }
        else {
            if ship:body:name = "minmus" {
                set StartPoint to -altitude / 1500.
            }
            else {
                set StartPoint to -altitude / 1000.
            }
        }
    }
    else {
        set StartPoint to 0.
    }
    set ProgradeVelocity to StartPoint.
    //print "Prograde before correction: " + round(ProgradeVelocity, 1).

    local RotationTime to (TimeToBurn + DegreestoLDGzone / 360 * ship:orbit:period).
    local BodyRotation to mod(RotationTime / body:rotationperiod * 360, 360).
    local OrbitRotation to mod(RotationTime / ship:orbit:period, 360).

    if ship:body:atm:exists {
        set LngError to 9999.
        //clearvecdraws().

        local LZPos to -angleaxis(BodyRotation, latlng(90,0):position - body:position) * (landingzone:position - body:position).
        set ApproachUPVector to LZPos:normalized.
        set ApproachVector to velocityat(ship, time:seconds + RotationTime):orbit:normalized.

        //local NewPos to positionat(ship, time:seconds + RotationTime).
        //set apprvec to vecdraw(NewPos, 2500000 * ApproachVector, green, "Approach Vector", 1, true).
        //set apprupvec to vecdraw(NewPos, 2500000 * ApproachUpVector, cyan, "Approach Up Vector", 1, true).

        until abs(LngError) < 2500 {
            SendPing().
            set burn to node(deorbitburnstarttime, 0, 0, ProgradeVelocity).
            add burn.
            set calcTime to time:seconds.

            until addons:tr:hasimpact {
                if time:seconds > calcTime + 0.25 {
                    set config:ipu to CPUSPEED.
                    return 0.
                }
            }

            if addons:tr:hasimpact {
                set ErrorVector to -angleaxis(BodyRotation, latlng(90,0):position - body:position) * (ADDONS:TR:IMPACTPOS:POSITION - landingzone:POSITION).
                //set errvec to vecdraw(NewPos, 2 * ErrorVector, Blue, "Error Vector", 1, true).
                wait 0.001.

                set LngError to vdot(ApproachVector, vxcl(ApproachUPVector, ErrorVector)) - body:radius*reDobMarginDeg*constant:pi/180.
                //set message2:text to "<b>Longitudinal Error: </b>" + round(LngError / 1000, 1) + "km".
                print "Lng Error: " + round(LngError).

                if abs(LngError) < 1000 {
                    break.
                }

                if RSS {
                    set ProgradeVelocity to ProgradeVelocity - LngError / 500000.
                }
                else if KSRSS {
                    set ProgradeVelocity to ProgradeVelocity - LngError / 35000.
                }
                else {
                    set ProgradeVelocity to ProgradeVelocity - LngError / 10000.
                }
            }
            else {
                set config:ipu to CPUSPEED.
                return 0.
            }
            if abs(ProgradeVelocity) > 250 {
                set config:ipu to CPUSPEED.
                return 0.
            }
            remove burn.
            wait until not (addons:tr:hasimpact).
        }
        if addons:tr:hasimpact {
            if sqrt(max(0, (landingzone:position - addons:tr:impactpos:position):sqrmagnitude - (body:radius*reDobMarginDeg*constant:pi/180)^2)) > LateralAcceptanceLimit {
                //wait 3.
                remove burn.
                //print TimeToBurn.
                set TimeToBurn to CalculateDeOrbitBurn(TimeToBurn + 0.9 * ship:orbit:period).
                set deorbitburnstarttime to timestamp(time:seconds + TimeToBurn).
                //print TimeToBurn.
                return DeOrbitVelocity().
            }
        }
    }
    else {
        set NormalVelocity to 0.
        if ship:body:name = "Minmus" or ship:body:name = "Gilly" or ship:body:name = "Ike" {
            set SafeAltOverLZ to 500.
        }
        set GoalAltOverLZ to landingzone:terrainheight + SafeAltOverLZ.
        set x to (deorbitburnstarttime + 0.24 * ship:orbit:period):seconds - time:seconds.
        set OVHDlng to -9999.
        until OVHDlng > landingzone:lng {
            set OVHDlng to ship:body:geopositionof(positionat(ship, time:seconds + x)):lng.
            set x to x + 1.
        }
        set TimeToOVHD to x.

        local LZPos to -angleaxis(BodyRotation, latlng(90,0):position - body:position) * (landingzone:position - body:position).
        set ApproachUPVector to LZPos:normalized.
        set ApproachVector to velocityat(ship, time:seconds + RotationTime):orbit:normalized.

        //set ApproachUPVector to (landingzone:position - body:position):normalized.
        //set ApproachVector to vxcl(ApproachUPVector, velocityat(ship, timestamp(time:seconds + x)):surface):normalized.
        until false {
            SendPing().
            set burn to node(deorbitburnstarttime, 0, NormalVelocity, ProgradeVelocity).
            add burn.

            if addons:tr:hasimpact {
                if RSS {
                    set x to min(x - 5, addons:tr:TIMETILLIMPACT - 60).
                }
                else {
                    set x to min(x - 5, addons:tr:TIMETILLIMPACT - 20).
                }
            }
            else {
                set x to x - 5.
            }
            set OVHDlng to -9999.
            until OVHDlng > landingzone:lng + x / ship:body:rotationperiod * 360 {
                set OVHDlng to ship:body:geopositionof(positionat(ship, time:seconds + x)):lng.
                set x to x + 1.
            }
            set TimeToOVHD to x.
            set AltitudeOverLZ to ship:body:altitudeof(positionat(ship, time:seconds + TimeToOVHD)).

            //print "OVHD Point: " + ship:body:geopositionof(positionat(ship, time:seconds + TimeToOVHD)):lng.
            print "Time to overhead: " + round(TimeToOVHD).
            print "Altitude over LZ: " + round(AltitudeOverLZ) + "   /   " + round(GoalAltOverLZ).

            //set OVHDpoint to vecdraw(positionat(ship, time:seconds + TimeToOVHD), ship:position - positionat(ship, time:seconds + TimeToOVHD), green, "OVHD Point", 1, true).

            set ApproachVector to vxcl(ApproachUPVector, velocityat(ship, timestamp(time:seconds + x)):surface):normalized.
            set LZatNewTime to latlng(landingzone:lat, landingzone:lng + TimeToOVHD / body:rotationperiod * 360).
            set ToLZVector to (LZatNewTime:position - positionat(ship, time:seconds + TimeToOVHD)).
            set ApproachLateralError to vdot(AngleAxis(-90, ApproachUPVector) * ApproachVector, ToLZVector).

            //set apprvec to vecdraw(ship:position, 25 * ApproachVector, green, "Approach Vector", 1, true).
            //set tolzvec to vecdraw(positionat(ship, time:seconds + TimeToOVHD), ToLZVector, blue, "toLZ Vector", 1, true).
            wait 0.001.

            print "Lateral Difference: " + ApproachLateralError.

            if abs(AltitudeOverLZ - GoalAltOverLZ) < 100 and abs(ApproachLateralError) < 1 {
                break.
            }
            set ProgradeVelocity to ProgradeVelocity - ((ship:body:altitudeof(positionat(ship, time:seconds + TimeToOVHD)) - GoalAltOverLZ) / 10000).
            set NormalVelocity to NormalVelocity + ApproachLateralError / 5000.
            remove burn.
            wait until not (addons:tr:hasimpact).

            if abs(ProgradeVelocity) > 1000 or abs(NormalVelocity) > 250 {
                set ProgradeVelocity to 0.
                set NormalVelocity to 0.
                clearscreen.
                break.
            }
        }
        remove burn.
        set config:ipu to CPUSPEED.
        set AltitudeOverLZ to AltitudeOverLZ - landingzone:terrainheight.
        return list(ProgradeVelocity, NormalVelocity, AltitudeOverLZ).
    }
    remove burn.
    set config:ipu to CPUSPEED.
    return ProgradeVelocity.
}



function timeSpanCalculator {
    parameter InputTimeSpan.
    local input to timespan(InputTimeSpan).
    set inputprocessed to "".
    if input > 0 {
        if input:year > 0 {set inputprocessed to input:year + "y".}
        if input:day > 0 {set inputprocessed to inputprocessed + input:day + "d".}
        if input:hour > 0 {set inputprocessed to inputprocessed + input:hour + "h".}
        if input:minute > 0 and input:year = 0 {set inputprocessed to inputprocessed + input:minute + "m".}
        if input:year = 0 and input:day = 0 {
            set inputprocessed to inputprocessed + input:second + "s".
        }
    }
    else {
        if input:year < -1 {set inputprocessed to (input:year + 1) + "y".}
        if input:day < -1 {set inputprocessed to inputprocessed + (input:day + 1) + "d".}
        if input:hour < -1 {set inputprocessed to inputprocessed + (input:hour + 1) + "h".}
        if input:minute < -1 and input:year = -1 {set inputprocessed to inputprocessed + (input:minute + 1) + "m".}
        if input:year = -1 and input:day = -1 {
            set inputprocessed to inputprocessed + (input:second + 1) + "s".
        }
    }
    return inputprocessed.
}






function ClearInterfaceAndSteering {
    ShowHomePage().
    wait 0.001.
    lock throttle to 0.
    set ship:control:pilotmainthrottle to 0.
    set ApproachVector to v(0,0,0).
    ShutDownAllEngines().
    set ship:control:translation to v(0, 0, 0).
    unlock steering.
    set runningprogram to "None".
    if hasnode {
        remove nextnode.
        wait 0.001.
    }
    InhibitButtons(0, 1, 1).
    set message1:text to "".
    set message2:text to "".
    set message3:text to "".
    set message1:style:textcolor to white.
    set message2:style:textcolor to white.
    set message3:style:textcolor to white.
    set maneuver2label1:text to "".
    set maneuver3label1:text to "".
    set maneuver3label2:text to "".
    set maneuver3label3:text to "".
    set executeconfirmed to false.
    set cancelconfirmed to false.
    set cancel:text to "<b>CANCEL</b>".
    //set TwoVacEngineLanding to false.
    //set FourVacBrakingBurn to false.
    set landbutton:pressed to false.
    set launchbutton:pressed to false.
    wait 0.001.
    unlock throttle.
    set LandButtonIsRunning to false.
    set LaunchButtonIsRunning to false.
    IgnitionChancesOpen:show().
    scalebutton:show().
    wait 0.001.
    ToggleHeaderTank(1).
    if Boosterconnected {
        HideEngineToggles(1).
    }
    else {
        HideEngineToggles(0).
    }
    wait 0.001.
    if ShipType = "Cargo" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_cargo".
    }
    if ShipType = "Crew" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_crew".
    }
    if ShipType = "Block1" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1".
    }
    if ShipType = "Block1Cargo" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1cargo".
    }
    if ShipType = "Block1CargoExp" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1cargoexp".
    }
    if ShipType = "Block1Exp" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1exp".
    }
    if ShipType = "Block1PEZ" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1PEZ".
    }
    if ShipType = "Block1PEZExp" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1PEZexp".
    }
    if ShipType = "Tanker" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_tanker".
    }
    if ShipType = "Expendable" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_expendable".
    }
    if ShipType = "Depot" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_depot".
    }
    set launchlabel:style:textcolor to white.
    set launchlabel:style:bg to "starship_img/starship_background_dark".
    set landlabel:style:textcolor to white.
    set landlabel:style:bg to "starship_img/starship_background_dark".
    if defined AltitudeOverLZ {
        unset AltitudeOverLZ.
    }
    set ApproachVector to v(0,0,0).
    set LZFinderCancelled to false.
    set config:ipu to CPUSPEED.
    if kuniverse:timewarp:warp > 0 {
        set kuniverse:timewarp:warp to 0.
    }
    set t to 0.
    LogToFile("Interface cleared").
}














//-----------------Engine Functions----------------------//

function ActivateEngines {
    parameter WhichEngines.
    if WhichEngines = 0 {
        if SLEngines[0]:hassuffix("activate") if random() < SLIgnCha/100 SLEngines[0]:activate.
        if SLEngines[1]:hassuffix("activate") if random() < SLIgnCha/100 SLEngines[1]:activate.
        if SLEngines[2]:hassuffix("activate") if random() < SLIgnCha/100 SLEngines[2]:activate.
        if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
        if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
        if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleGimbal"):SetField("gimbal limit", 100).
        LogToFile("SL Engine Start Successful!").
    }
    else {
        if not SHipType:contains("SN") for eng in VACEngines {
            if eng:hassuffix("activate") if random() < VCIgnCha/100 eng:activate.
        }
        LogToFile("VAC Engine Start Successful!").
    }
    sCMNTank:shutdown.
}


function ShutDownAllEngines {
    if quickengine1:pressed = true {
        set quickengine1:pressed to false.
    }
    set quickengine1:pressed to true.
}


function confirm {
    set executeconfirmed to 0.
    set cancelconfirmed to 0.
    Droppriority().
    until executeconfirmed or cancelconfirmed {
        BackGroundUpdate().
    }
    if executeconfirmed {set action to 1.}
    if cancelconfirmed {set action to 0.}
    set executeconfirmed to 0.
    set cancelconfirmed to 0.
    return action.
}




function SendPing {
    if defined watchdog {
        sendMessage(Processor(volume("watchdog")), "ping").
    }
}


function ShowButtons {
    parameter show.
    if show = 0 {
        launchbutton:hide().
        landbutton:hide().
        wait until not (launchbutton:visible) and not (landbutton:visible).
        launchlabel:show().
        landlabel:show().
    }
    if show = 1 {
        launchlabel:hide().
        landlabel:hide().
        wait until not (launchlabel:visible) and not (landlabel:visible).
        launchbutton:show().
        landbutton:show().
    }
}


function ShowHomePage {
    set settingsbutton:pressed to false.
    set cargobutton:pressed to false.
    set statusbutton:pressed to false.
    set orbitbutton:pressed to false.
    set attitudebutton:pressed to false.
    set enginebutton:pressed to false.
    set crewbutton:pressed to false.
    set towerbutton:pressed to false.
    set maneuverbutton:pressed to false.
    mainbox:showonly(flightstack).
    LogToFile("Interface set to Main Screen").
}


function LogToFile {
    parameter msg.
    if quicksetting3:pressed {
        if homeconnection:isconnected {
            if msg = "Re-Entry Telemetry" {
                if defined PrevLogTimeLanding {
                    set TimeStep to 1.
                    if RadarAlt > 550 {set TimeStep to 1.}
                    else {set TimeStep to 0.25.}
                    if timestamp(time:seconds) > PrevLogTimeLanding + TimeStep {
                        if (landingzone:lng - ship:geoposition:lng) < -180 {
                            set LngDistanceToTarget to ((landingzone:lng - ship:geoposition:lng + 360) * Planet1Degree).
                            set LatDistanceToTarget to max(landingzone:lat - ship:geoposition:lat, ship:geoposition:lat - landingzone:lat) * Planet1Degree.
                            if LatDistanceToTarget < 0 {set LatDistanceToTarget to -1 * LatDistanceToTarget.}
                            set DistanceToTarget to sqrt(LngDistanceToTarget * LngDistanceToTarget + LatDistanceToTarget * LatDistanceToTarget).
                        }
                        else {
                            set LngDistanceToTarget to ((landingzone:lng - ship:geoposition:lng) * Planet1Degree).
                            set LatDistanceToTarget to max(landingzone:lat - ship:geoposition:lat, ship:geoposition:lat - landingzone:lat) * Planet1Degree.
                            if LatDistanceToTarget < 0 {set LatDistanceToTarget to -1 * LatDistanceToTarget.}
                            set DistanceToTarget to sqrt(LngDistanceToTarget * LngDistanceToTarget + LatDistanceToTarget * LatDistanceToTarget).
                        }
                        if alt:radar > 1500 {
                            if homeconnection:isconnected {
                                LOG ("Time: " + timestamp():clock + "   Dist: " + round(DistanceToTarget, 3) + "km   Alt: " + round(altitude) + "m   Vert Speed: " + round(ship:verticalspeed,1) + "m/s   Airspeed: " + round(airspeed, 1) + "m/s   Trk/X-Trk Error: " + round((LngLatErrorList[0] + LngLatOffset) / 1000, 3) + "km  " + round((LngLatErrorList[1] / 1000), 3) + "km") to "0:/FlightData.txt".
                            }
                            if homeconnection:isconnected {
                                LOG ("                 Actual AoA: " + round(vang(ship:facing:forevector, velocity:surface), 1) + "°   Throttle: " + (100 * throttle) + "%   Battery: " + round(100 * (ship:electriccharge / ELECcap), 2) + "%   Mass: " + round(ship:mass * 1000, 3) + "kg") to "0:/FlightData.txt".
                            }
                            if homeconnection:isconnected {
                                LOG ("                 Radar Altitude: " + round(RadarAlt, 1) + "m") to "0:/FlightData.txt".
                            }
                            if homeconnection:isconnected {
                                LOG "" to "0:/FlightData.txt".
                            }
                            if homeconnection:isconnected {
                                LOG (timestamp():clock + "," + DistanceToTarget + "," + altitude + "," + ship:verticalspeed + "," + airspeed + "," + (LngLatErrorList[0] + LngLatOffset) + "," + LngLatErrorList[1] + "," + vang(ship:facing:forevector, velocity:surface) + "," + (100 * throttle) + "," + (100 * (LFShip / LFShipCap)) + "," + (ship:mass * 1000) + "," + RadarAlt) to "0:/LandingData.csv".
                            }
                        }
                        else {
                            LOG ("Time: " + timestamp():clock + "   Dist: " + round(DistanceToTarget, 3) + "km   Alt: " + round(altitude) + "m   Vert Speed: " + round(ship:verticalspeed,1) + "m/s   Airspeed: " + round(airspeed, 1) + "m/s   Trk/X-Trk Error: " + round((LngLatErrorList[0] + LngLatOffset) / 1000, 3) + "km  " + round((LngLatErrorList[1] / 1000), 3) + "km") to "0:/FlightData.txt".
                            LOG ("                 Actual AoA: " + round(vang(ship:facing:forevector, velocity:surface), 1) + "°   Throttle: " + (100 * throttle) + "%   Battery: " + round(100 * (ship:electriccharge / ELECcap), 2) + "%   Mass: " + round(ship:mass * 1000, 3) + "kg") to "0:/FlightData.txt".
                            LOG ("                 Radar Altitude: " + round(RadarAlt, 1) + "m   Groundspeed: " + round(groundspeed,1) + "m/s") to "0:/FlightData.txt".
                            LOG "" to "0:/FlightData.txt".
                            LOG (timestamp():clock + "," + DistanceToTarget + "," + altitude + "," + ship:verticalspeed + "," + airspeed + "," + (LngLatErrorList[0] + LngLatOffset) + "," + LngLatErrorList[1] + "," + vang(ship:facing:forevector, velocity:surface) + "," + (100 * throttle) + "," + (100 * (ship:electriccharge / ELECcap)) + "," + (ship:mass * 1000) + "," + RadarAlt) to "0:/LandingData.csv".
                        }
                        set PrevLogTimeLanding to timestamp(time:seconds).
                    }
                }
                else {
                    set PrevLogTimeLanding to timestamp(time:seconds).
                    if homeconnection:isconnected {
                        LOG "Time, Distance to Target (km), Altitude (m), Vertical Speed (m/s), Airspeed (m/s), Track Error (m), Cross-Track Error (m), Actual AoA (°), Throttle (%), Battery (%), Mass (kg), Radar Altitude" to "0:/LandingData.csv".
                    }
                }
            }
            else if msg = "Launch Telemetry" {
                if defined PrevLogTimeLaunch {
                    set TimeStep to 1.
                    if timestamp(time:seconds) > PrevLogTimeLaunch + TimeStep {
                        set DistanceToTarget to ((landingzone:lng - ship:geoposition:lng) * Planet1Degree).
                        LOG ("Time: " + timestamp():clock + "   Dist: " + round(DistanceToTarget, 3) + "km   Alt: " + round(altitude) + "m   Vert Speed: " + round(ship:verticalspeed,1) + "m/s   Airspeed: " + round(airspeed, 1) + "m/s   Trk/X-Trk Error: " + 0 + "km  " + 0 + "km") to "0:/FlightData.txt".
                        LOG ("                 Actual AoA: " + round(vang(ship:facing:forevector, velocity:surface), 1) + "°   Throttle: " + (100 * throttle) + "%   Battery: " + round(100 * (ship:electriccharge / ELECcap), 2) + "%   Mass: " + round(ship:mass * 1000, 3) + "kg") to "0:/FlightData.txt".
                        LOG ("                 Radar Altitude: " + round(RadarAlt,1) + "m") to "0:/FlightData.txt".
                        LOG "" to "0:/FlightData.txt".
                        LOG (timestamp():clock + "," + DistanceToTarget + "," + altitude + "," + ship:verticalspeed + "," + airspeed + "," + 0 + "," + 0 + "," + vang(ship:facing:forevector, velocity:surface) + "," + (100 * throttle) + "," + (100 * (ship:electriccharge / ELECcap)) + "," + (ship:mass * 1000) + "," + RadarAlt) to "0:/LaunchData.csv".
                        set PrevLogTimeLaunch to timestamp(time:seconds).
                    }
                }
                else {
                    set PrevLogTimeLaunch to timestamp(time:seconds).
                    LOG "Time, Distance to Target (km), Altitude (m), Vertical Speed (m/s), Airspeed (m/s), Track Error (m), Cross-Track Error (m), Actual AoA (°), Throttle (%), Battery (%), Mass (kg), Radar Altitude" to "0:/LaunchData.csv".
                }
            }
            else {
                if homeconnection:isconnected {
                    LOG "" to "0:/FlightData.txt".
                }
                if homeconnection:isconnected {
                    LOG "Time: " + timestamp():clock + "   " + msg to "0:/FlightData.txt".
                }
                if homeconnection:isconnected {
                    LOG "" to "0:/FlightData.txt".
                }
                if homeconnection:isconnected {
                    LOG "" to "0:/FlightData.txt".
                }
            }
        }
    }
}


function SaveToSettings {
    parameter key.
    parameter value.
    if homeconnection:isconnected {
        set L to readjson("0:/settings.json").
        set L[key] to value.
        writejson(L, "0:/settings.json").
    }
    else {
        print "No connection, " + (key) + " : " +  (value) + " not saved".
    }
}


function HideEngineToggles {
    parameter hide.
    if hide {
        set EngineTogglesHidden to true.
        enginecheckboxes:hide().
        set engine1label1:style:margin:left to 35.
        set engine2label1:style:margin:left to 35.
        set engine2label2:style:overflow:left to 131.
        set engine2label2:style:overflow:right to -70.
        set engine3label1:style:margin:left to 37.
        set engine3label2:style:align to "LEFT".
        set engine1label4:style:align to "RIGHT".
        set engine3label2:style:margin:left to 15.
        set engine3label4:style:margin:left to 35.
        set engine2label4:style:margin:left to 35.
        set engine2label4:style:overflow:left to -79.
        set engine2label4:style:overflow:right to 139.
        if Boosterconnected {
            set engine1label4:text to "".
            set engine2label3:style:overflow:left to 23.
            set engine2label3:style:overflow:right to 43.
            set engine2label3:style:overflow:top to 8.
            set engine2label3:style:overflow:bottom to 71.
        }
        else {
            set engine2label3:style:overflow:left to 65.
            set engine2label3:style:overflow:right to 65.
            set engine2label3:style:overflow:top to -5.
            set engine2label3:style:overflow:bottom to 55.
            if NrOfVacEngines = 6 {
                set engine2label3:style:bg to "starship_img/starship_9engine_none_active".
            }
            if NrOfVacEngines = 3 {
                set engine2label3:style:bg to "starship_img/starship_6engine_none_active".
            }
            set engine1label4:text to "-".
        }
    }
    else {
        set EngineTogglesHidden to false.
        enginecheckboxes:show().
        set engine1label1:style:margin:left to 5.
        set engine2label1:style:margin:left to 10.
        set engine2label2:style:overflow:left to 110.
        set engine2label2:style:overflow:right to -50.
        set engine3label1:style:margin:left to 8.
        set engine3label2:style:align to "CENTER".
        set engine3label2:style:margin:left to 5.
        set engine3label4:style:margin:left to 0.
        set engine2label4:style:margin:left to 20.
        set engine2label3:style:overflow:left to 65.
        set engine2label3:style:overflow:right to 65.
        set engine2label3:style:overflow:top to -5.
        set engine2label3:style:overflow:bottom to 55.
        set engine2label4:style:overflow:left to -50.
        set engine2label4:style:overflow:right to 110.
        set engine1label4:text to "-".
        set engine1label4:style:align to "LEFT".
    }
}



function updateCargoPage {
    if not CargoPageIsRunning {
        set CargoPageIsRunning to true.
        if time:seconds > prevCargoPageTime + 0.1 {
            if NrofCargoItems = 0 {
                set cargo1label2:style:textcolor to grey.
                set cargo2label2:style:textcolor to grey.
                set cargo3label2:style:textcolor to grey.
                set cargo2label2:text to "-".
                set cargo3label2:text to "-".
            }
            else {
                set cargo1label2:style:textcolor to white.
                set cargo2label2:style:textcolor to white.
                set cargo3label2:style:textcolor to white.
                set cargo2label2:text to round(CargoMass) + " kg".
                if NrofCargoItems = 1 {
                    set cargo3label2:text to "1 Item<size=14> (" + round(CargoCG) + "i.u.)</size>".
                }
                else {
                    if Boosterconnected {
                        set cargo3label2:text to NrofCargoItems + " Items".
                    }
                    else {
                        if CargoCG > 100 {
                            set cargo3label2:text to NrofCargoItems + " Items<size=12> (" + round(CargoCG) + "i.u.)</size>".
                        }
                        else {
                            set cargo3label2:text to NrofCargoItems + " Items<size=14> (" + round(CargoCG) + "i.u.)</size>".
                        }
                    }
                }
            }
            if ShipType = "Crew" or ShipType = "Cargo" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp" or ShipType = "Block1PEZ" {
                for x in range(0, Nose:modules:length) {
                    if ShipType = "Crew" {
                        if Nose:getmodulebyindex(x):hasaction("toggle airlock") {
                            set AirlockStatus to Nose:getmodulebyindex(x):getfield("status").
                            if Nose:getmodulebyindex(x):hasevent("open airlock") and not (AirlockStatus = "Moving...") {
                                set AirlockStatus to "Closed".
                            }
                            else if Nose:getmodulebyindex(x):hasevent("close airlock") and not (AirlockStatus = "Moving...") {
                                set AirlockStatus to "Open".
                            }
                        }
                        if Nose:getmodulebyindex(x):hasaction("toggle docking hatch") {
                            set DockingHatchStatus to Nose:getmodulebyindex(x):getfield("status").
                            if Nose:getmodulebyindex(x):hasevent("open docking hatch") and not (DockingHatchStatus = "Moving...") {
                                set DockingHatchStatus to "Closed".
                            }
                            else if Nose:getmodulebyindex(x):hasevent("close docking hatch") and not (DockingHatchStatus = "Moving...") {
                                set DockingHatchStatus to "Open".
                            }
                        }
                    }
                    if ShipType = "Cargo" or ShipType = "Expendable" or ShipType = "Block1CargoExp" or ShipType = "Block1Exp" or ShipType = "Block1PEZExp"  or ShipType = "Block1PEZ" {
                        if Nose:getmodulebyindex(x):hasaction("toggle cargo door") {
                            set DockingHatchStatus to Nose:getmodulebyindex(x):getfield("status").
                        } else if Nose:getmodulebyindex(x):hasaction("toggle pez door") {
                            set DockingHatchStatus to Nose:getmodulebyindex(x):getfield("status").
                        }
                        if DockingHatchStatus = "Locked" and Nose:getmodulebyindex(x):hasevent("open cargo door") {
                            set cargoimage:style:bg to "starship_img/starship_cargobay_closed".
                            set cargo1text:style:textcolor to green.
                            set cargo1text:text to "Closed".
                        }
                        else if DockingHatchStatus = "Moving..." {
                            set cargoimage:style:bg to "starship_img/starship_cargobay_moving".
                            set cargo1text:style:textcolor to yellow.
                            set cargo1text:text to "Moving...".
                        }
                        else if DockingHatchStatus = "Locked" and Nose:getmodulebyindex(x):hasevent("close cargo door") {
                            set cargoimage:style:bg to "starship_img/starship_cargobay_open".
                            set cargo1text:style:textcolor to green.
                            set cargo1text:text to "Open".
                        } 
                        
                        else if DockingHatchStatus = "Locked" and Nose:getmodulebyindex(x):hasevent("open pez door") {
                            set cargoimage:style:bg to "starship_img/starship_cargobay_closed".
                            set cargo1text:style:textcolor to green.
                            set cargo1text:text to "Closed".
                        }
                        else if DockingHatchStatus = "Moving..." {
                            set cargoimage:style:bg to "starship_img/starship_cargobay_moving".
                            set cargo1text:style:textcolor to yellow.
                            set cargo1text:text to "Moving...".
                        }
                        else if DockingHatchStatus = "Locked" and Nose:getmodulebyindex(x):hasevent("close pez door") {
                            set cargoimage:style:bg to "starship_img/starship_cargobay_open".
                            set cargo1text:style:textcolor to green.
                            set cargo1text:text to "Open".
                        }
                    }
                }
                if ShipType = "Crew" {
                    if AirlockStatus = "Open" and DockingHatchStatus = "Open" and not (AirlockStatus = "Moving...") and not (DockingHatchStatus = "Moving...") {
                        set cargo1text:text to "Open".
                        set cargo1text:style:textcolor to green.
                    }
                    else if AirlockStatus = "Moving..." or DockingHatchStatus = "Moving..." {
                        set cargo1text:text to "Moving...".
                        set cargo1text:style:textcolor to yellow.
                    }
                    else {
                        set cargo1text:text to "Closed".
                        set cargo1text:style:textcolor to green.
                    }
                    if AirlockStatus = "Closed" and DockingHatchStatus = "Closed" {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_closed_airlock_closed".
                    }
                    if AirlockStatus = "Open" and DockingHatchStatus = "Open" {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_open_airlock_open".
                    }
                    if AirlockStatus = "Moving..." and DockingHatchStatus = "Open" {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_open_airlock_moving".
                    }
                    if AirlockStatus = "Open" and DockingHatchStatus = "Moving..." {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_moving_airlock_open".
                    }
                    if AirlockStatus = "Moving..." and DockingHatchStatus = "Closed" {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_closed_airlock_moving".
                    }
                    if AirlockStatus = "Closed" and DockingHatchStatus = "Moving..." {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_moving_airlock_closed".
                        set cargo1text:style:textcolor to yellow.
                    }
                    if AirlockStatus = "Moving" and DockingHatchStatus = "Moving..." {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_moving_airlock_moving".
                    }
                    if AirlockStatus = "Open" and DockingHatchStatus = "Closed" {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_closed_airlock_open".
                    }
                    if AirlockStatus = "Closed" and DockingHatchStatus = "Open" {
                        set cargoimage:style:bg to "starship_img/starship_crew_hatch_open_airlock_closed".
                    }
                }
            }
            set prevCargoPageTime to time:seconds.
        }
        set CargoPageIsRunning to false.
    }
}


function updateTower {
    if not towerPageIsRunning {
        set towerPageIsRunning to true.
        if TargetOLM or OnOrbitalMount {
            if OnOrbitalMount {
                if homeconnection:isconnected {
                    if exists("0:/settings.json") {
                        set L to readjson("0:/settings.json").
                        if L:haskey("Tower:arms:rotation") {
                            set tower4label2:text to "<b>" + round(L["Tower:arms:rotation"], 1):tostring + "/" + towerrot + "°</b>".
                            set tower4label3:text to "<b>" + round(L["Tower:arms:angle"], 1):tostring + "/" + towerang + "°</b>".
                            if RSS {
                                set tower4label4:text to "<b>" + round(104 - L["Tower:arms:height"], 1):tostring + "/" + towerhgt + "m</b>".
                            }
                            else {
                                set tower4label4:text to "<b>" + round(65 - L["Tower:arms:height"], 1):tostring + "/" + towerhgt + "m</b>".
                            }
                            set tower12label2:text to "<b>" + round(L["Tower:pushers:extension"], 2):tostring + "/" + towerpushfwd + "m</b>".
                            if towerstab = 0 {
                                set tower12label3:text to "<b>STOWED</b>".
                            }
                            else {
                                set tower12label3:text to "<b>ACTIVE</b>".
                            }
                        }
                    }
                }
            }
            else if Vessel(TargetOLM):distance < 500 {
                if homeconnection:isconnected {
                    if exists("0:/settings.json") {
                        set L to readjson("0:/settings.json").
                        if L:haskey("Tower:arms:rotation") {
                            set tower4label2:text to "<b>" + round(L["Tower:arms:rotation"], 1):tostring + "/" + towerrot + "°</b>".
                            set tower4label3:text to "<b>" + round(L["Tower:arms:angle"], 1):tostring + "/" + towerang + "°</b>".
                            if RSS {
                                set tower4label4:text to "<b>" + round(104 - L["Tower:arms:height"], 1):tostring + "/" + towerhgt + "m</b>".
                            }
                            else {
                                set tower4label4:text to "<b>" + round(65 - L["Tower:arms:height"], 1):tostring + "/" + towerhgt + "m</b>".
                            }
                            set tower12label2:text to "<b>" + round(L["Tower:pushers:extension"], 2):tostring + "/" + towerpushfwd + "m</b>".
                            if L["Tower:Stabilizers:extension"] = 0 {
                                set tower12label3:text to "<b>STOWED</b>".
                            }
                            else {
                                set tower12label3:text to "<b>ACTIVE</b>".
                            }
                        }
                    }
                }
            }
        }
        set towerPageIsRunning to false.
    }
}


function SetRadarAltitude {
    if ship:rootpart = "SEP.23.SHIP.CREW" or ship:rootpart = "SEP.23.SHIP.CARGO" or ship:rootpart = "SEP.23.SHIP.TANKER" or ship:rootpart = "SEP.24.SHIP.NOSECONE" {
        if RSS {
            set ShipBottomRadarHeight to 39.5167.
        }
        else {
            set ShipBottomRadarHeight to 24.698.
        }
    }
    else {
        if RSS {
            set ShipBottomRadarHeight to 14.64.
        }
        else {
            set ShipBottomRadarHeight to 9.15.
        }
    }
    if ShipType:contains("SN") set ShipBottomRadarHeight to ShipBottomRadarHeight + 0.75*Scale.
    if ShipType:contains("Block2") set ShipBottomRadarHeight to ShipBottomRadarHeight + 1.2*Scale.
    if ShipType:contains("Block3") set ShipBottomRadarHeight to ShipBottomRadarHeight + 4.4*Scale.
    if FNBship and ShipType:contains("Block2") set ShipBottomRadarHeight to ShipBottomRadarHeight + 2*Scale.
    else set ShipBottomRadarHeight to ShipBottomRadarHeight - 1*Scale.
    if TargetOLM and not (LandSomewhereElse) {
        if RSS {
            lock RadarAlt to altitude - max(ship:geoposition:terrainheight, 0) - ArmsHeight + (39.5167 - ShipBottomRadarHeight) - 0.1.
        }
        else {
            lock RadarAlt to altitude - max(ship:geoposition:terrainheight, 0) - ArmsHeight + (24.698 - ShipBottomRadarHeight) - 0.1.
        }
        LogToFile("Radar Altitude set.. (" + round(ArmsHeight + (39.5167 - ShipBottomRadarHeight) - 0.1, 1) + ")").
    }
    else {
        lock RadarAlt to alt:radar - ShipBottomRadarHeight + 0.1.
        LogToFile("Radar Altitude set (no OLM)").
    }
}


function SetPlanetData {
    set Planet1Degree to (ship:body:radius / 1000 * 2 * constant:pi) / 360.
    set Planet1G to CONSTANT():G * (ship:body:mass / (ship:body:radius * ship:body:radius)).
    if ship:body:atm:sealevelpressure > 0.5 {
        if alt:radar < 22000*(Scale^0.4) and airspeed < 300 and verticalspeed < -15 {
            set PlotAoA to LandingAoA.
            set DescentAngles to list(PlotAoA, PlotAoA, PlotAoA, PlotAoA).
        }
        else {
            set DescentAngles to list(PlotAoA, PlotAoA - 1*Scale, PlotAoA, LandingAoA). 
        }
        if RSS {
            set LongitudinalAcceptanceLimit to 420000.
            set LateralAcceptanceLimit to 90000.
        }
        else if KSRSS {
            set LongitudinalAcceptanceLimit to 65000.
            set LateralAcceptanceLimit to 46000.
        }
        else {
            set LongitudinalAcceptanceLimit to 40000.
            set LateralAcceptanceLimit to 35000.
        }
    }
    if ship:body:atm:sealevelpressure < 0.5 {
        set DescentAngles to list(aoa, aoa, aoa, aoa).
        if RSS {
            set LongitudinalAcceptanceLimit to 130000.
            set LateralAcceptanceLimit to 48000.
        }
        else if KSRSS {
            set LongitudinalAcceptanceLimit to 90000.
            set LateralAcceptanceLimit to 46000.
        }
        else {
            set LongitudinalAcceptanceLimit to 20000.
            set LateralAcceptanceLimit to 12000.
        }
    }
    if KUniverse:activevessel = vessel(ship:name) {
        wait 0.001.
        if KUniverse:activevessel = vessel(ship:name) and not Hotstaging {
            set addons:tr:descentmodes to list(true, true, true, true).
            set addons:tr:descentgrades to list(false, false, false, false).
            if KUniverse:activevessel = vessel(ship:name) {
                set addons:tr:descentangles to DescentAngles.
                if defined landingzone {
                    ADDONS:TR:SETTARGET(landingzone).
                }
            }
        }
    }
}


function CheckSlope {
    parameter SetNewLZNow.
    set config:ipu to 2000.
    set IsLandingZoneOkay to false.
    set SuggestedLZ to landingzone.
    set OffsetTargetLat to 0.
    set OffsetTargetLng to 0.
    set NewOffsetTargetLat to 0.
    set NewOffsetTargetLng to 0.
    set iteration to 0.
    set number to 0.
    set targetLZheight to landingzone:terrainheight.
    set StepDistance to 50 / (1000 * Planet1Degree).
    set IsOriginalTarget to false.
    set LowestSlopeDictionary to lexicon().
    set multiplier to 2.
    if SetNewLZNow {
        if addons:tr:hasimpact {
            set impactpos to addons:tr:impactpos.
            set landingzone to latlng(ship:body:geopositionOf(impactpos:position + GSVec*20):lat, ship:body:geopositionOf(impactpos:position + GSVec*10):lng).
        }
        else {
            set landingzone to latlng(ship:body:geopositionOf(ship:position + GSVec*20):lat, ship:body:geopositionOf(ship:position + GSVec*10):lng).
        }
    }
    until IsLandingZoneOkay or cancelconfirmed {
        if ClosingIsRunning or cancelconfirmed or SetNewLZNow and iteration > 3 {
            break.
        }
        if landingzone:terrainheight < 0 {
            set IsLandingZoneOkay to true.
            set DistanceFromTargetLZ to 0.
            set SuggestedLZ to latlng(round(landingzone:lat + OffsetTargetLat, 4), round(landingzone:lng + OffsetTargetLng, 4)).
            set Slope to 0.
            break.
        }
        SendPing().
        set heightWest to latlng(landingzone:lat + OffsetTargetLat, landingzone:lng + OffsetTargetLng - 0.125 * StepDistance):terrainheight.
        set heightEast to latlng(landingzone:lat + OffsetTargetLat, landingzone:lng + OffsetTargetLng + 0.125 * StepDistance):terrainheight.
        set heightNorth to latlng(landingzone:lat + OffsetTargetLat + 0.125 * StepDistance, landingzone:lng + OffsetTargetLng):terrainheight.
        set heightSouth to latlng(landingzone:lat + OffsetTargetLat - 0.125 * StepDistance, landingzone:lng + OffsetTargetLng):terrainheight.
        set targetLZheight to latlng(landingzone:lat + OffsetTargetLat, landingzone:lng + OffsetTargetLng):terrainheight.
        set SlopeWest to arctan((heightWest - targetLZheight) / (0.125 * StepDistance * 1000 * Planet1Degree)).
        set SlopeEast to arctan((heightEast - targetLZheight) / (0.125 * StepDistance * 1000 * Planet1Degree)).
        set SlopeNorth to arctan((heightNorth - targetLZheight) / (0.125 * StepDistance * 1000 * Planet1Degree)).
        set SlopeSouth to arctan((heightSouth - targetLZheight) / (0.125 * StepDistance * 1000 * Planet1Degree)).
        //clearscreen.
        //print "iteration: " + iteration.
        //print "number: " + number.
        //print latlng(landingzone:lat + OffsetTargetLat, landingzone:lng + OffsetTargetLng).
        //print "Max Upslope: " + max(max(max(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth).
        //print "Max Downslope: " + min(min(min(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth).
        //print "Max Slope: " + max(max(max(max(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth), -1 * min(min(min(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth)).
        //print "LatOffset: " + OffsetTargetLat.
        //print "LngOffset: " + OffsetTargetLng.
        //print "StepDistance: " + StepDistance.
        //print "Slope to West: " + SlopeWest.
        //print "Slope to East: " + SlopeEast.
        //print "Slope to North: " + SlopeNorth.
        //print "Slope to South: " + SlopeSouth.
        //print "Target Height: " + TargetLZheight.
        //print heightWest.
        //print heightEast.
        //print heightNorth.
        //print heightSouth.

        if SlopeWest > MaxTilt or SlopeWest < -MaxTilt or SlopeEast > MaxTilt or SlopeEast < -MaxTilt or SlopeNorth > MaxTilt or SlopeNorth < -MaxTilt or SlopeSouth > MaxTilt or SlopeSouth < -MaxTilt {
            if OffsetTargetLat = iteration * multiplier * StepDistance and OffsetTargetLng = iteration * -multiplier * StepDistance and number > 1 {
                set iteration to iteration + 1.
                set number to 0.
                set OffsetTargetLat to iteration * multiplier * StepDistance.
                set OffsetTargetLng to iteration * -multiplier * StepDistance.
            }
            else {
                set number to number + 1.
                set NewOffsetTargetLat to OffsetTargetLat.
                set NewOffsetTargetLng to OffsetTargetLng.
                if round(OffsetTargetLat, 4) = round(iteration * multiplier * StepDistance, 4) {
                    if round(OffsetTargetLng, 4) = round(iteration * multiplier * StepDistance, 4) {}
                    else {
                        set NewOffsetTargetLng to OffsetTargetLng + multiplier * StepDistance.
                    }
                }
                if round(OffsetTargetLng, 4) = round(iteration * multiplier * StepDistance, 4) {
                    if round(OffsetTargetLat, 4) = round(iteration * -multiplier * StepDistance, 4) {}
                    else {
                        set NewOffsetTargetLat to OffsetTargetLat - multiplier * StepDistance.
                    }
                }
                if round(OffsetTargetLat, 4) = round(iteration * -multiplier * StepDistance, 4) {
                    if round(OffsetTargetLng, 4) = round(iteration * -multiplier * StepDistance, 4) {}
                    else {
                        set NewOffsetTargetLng to OffsetTargetLng - multiplier * StepDistance.
                    }
                }
                if round(OffsetTargetLng, 4) = round(iteration * -multiplier * StepDistance, 4) {
                    if round(OffsetTargetLat, 4) = round(iteration * multiplier * StepDistance, 4) {}
                    else {
                        set NewOffsetTargetLat to OffsetTargetLat + multiplier * StepDistance.
                    }
                }
                if SetNewLZNow {
                    set Slope to max(max(max(max(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth), -1 * min(min(min(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth)).
                    LowestSlopeDictionary:add(((landingzone:lat + OffsetTargetLat) + "," + (landingzone:lng + OffsetTargetLng)), Slope).
                }
                if number > 0 {
                    set OffsetTargetLat to NewOffsetTargetLat.
                    set OffsetTargetLng to NewOffsetTargetLng.
                }
                if number > iteration * 8 {
                    set iteration to iteration + 1.
                    set number to 0.
                    set OffsetTargetLat to iteration * multiplier * StepDistance.
                    set OffsetTargetLng to iteration * -multiplier * StepDistance.
                }
            }
        }
        else {
            set IsLandingZoneOkay to true.
            set SuggestedLZ to latlng(round(landingzone:lat + OffsetTargetLat, 4), round(landingzone:lng + OffsetTargetLng, 4)).
        }
        set Slope to max(max(max(max(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth), -1 * min(min(min(SlopeWest, SlopeEast), SlopeNorth), SlopeSouth)).
        set DistanceFromTargetLZ to sqrt((OffsetTargetLat * 1000 * Planet1Degree) * (OffsetTargetLat * 1000 * Planet1Degree) + (OffsetTargetLng * 1000 * Planet1Degree) * (OffsetTargetLng * 1000 * Planet1Degree)).
        set SlopeAzimuth to vang(latlng(landingzone:lat + OffsetTargetLat, landingzone:lng + OffsetTargetLng):position - landingzone:position, north:vector).
        if OffsetTargetLng < 0 {
            set SlopeAzimuth to 360 - SlopeAzimuth.
        }
        set message3:text to "<b>Distance:</b>  " + round(DistanceFromTargetLZ) + "m     <b>Slope:</b>  <color=red>" + round(Slope, 1) + "°</color>     <b>Az:</b>  " + round(SlopeAzimuth) + "°".
    }
    if SetNewLZNow and not IsLandingZoneOkay {
        set LowestSlopeFound to 90.
        for pos in LowestSlopeDictionary:keys {
            if LowestSlopeDictionary[pos] < LowestSlopeFound {
                set LowestSlopeFound to LowestSlopeDictionary[pos].
                set LowestSlopeLZ to pos.
            }
        }
        set LowestSlopeLZ to LowestSlopeLZ:split(",").
        set SuggestedLZ to latlng(round(LowestSlopeLZ[0]:toscalar, 4), round(LowestSlopeLZ[1]:toscalar, 4)).
        print "Suggested LZ: " + SuggestedLZ + "   Slope: " + round(Slope, 1).
    }
    if landingzone:lat = SuggestedLZ:lat and landingzone:lng = SuggestedLZ:lng {
        set IsOriginalTarget to true.
    }
    set LZAlt to max(SuggestedLZ:terrainheight, 0).
    print "New LDG Zone Terrain Height: " + round(LZAlt) + "m".
    set config:ipu to CPUSPEED.
    return list(IsOriginalTarget, SuggestedLZ, DistanceFromTargetLZ, Slope, LZAlt).
}


function LandAtOLM {
    if not (LandAtOLMisrunning) {
        set LandAtOLMisrunning to true.
        set TargetOLM to false.
        if STOCK {
            if ShipType:contains("SN") 
                set FlipAltitude to 730.
            else if ShipType:contains("Block1") {
                set FlipAltitude to 750.
            } else {
                set FlipAltitude to 720.
            }
        }
        else if KSRSS {
            if ShipType:contains("Block1") {
                set FlipAltitude to 728.
            } else {
                set FlipAltitude to 726.
            }
        }
        else {
            if ShipType:contains("SN") 
                set FlipAltitude to 720.
            else if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") {
                set FlipAltitude to 770.
            } else if ShipType:contains("Block1") {
                set FlipAltitude to 777.
            } else {
                set FlipAltitude to 750.
            }
        }
        list targets in shiplist.
        if shiplist:length > 0 {
            for x in shiplist {
                if x:name:contains("OrbitalLaunchMount") {
                    if vxcl(up:vector, x:position - landingzone:position):mag < 800 {
                        set TargetOLM to x:name.
                        LogToFile(("TargetOLM set to " + TargetOLM)).
                        SetRadarAltitude().
                        set TowerHeadingVector to angleAxis(-6,up:vector) * vCrs(up:vector, north:vector).
                        if alt:radar > 1000 and alt:radar < 10100 {
                            if not (Vessel(TargetOLM):isdead) {
                                when Vessel(TargetOLM):unpacked then {
                                    wait 0.01.
                                    if PadB set TowerHeadingVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Tower 2")[0]:position).
                                    else set TowerHeadingVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
                                    sendMessage(Vessel(TargetOLM), "MechazillaHeight,0.5,2").
                                    if not ShipLanded {if PadB sendMessage(Vessel(TargetOLM), "MechazillaArms,9.8,10,90,true").
                                    else sendMessage(Vessel(TargetOLM), "MechazillaArms,8.5,10,90,true").}
                                    sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,1,12,false").
                                    sendMessage(Vessel(TargetOLM), "MechazillaStabilizers,0").
                                    if RSS and PadB {
                                        set landingzone to latlng(round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2")[0]:position):lat, 7), round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2")[0]:position):lng, 7)).
                                    }
                                    else if PadB {
                                        set landingzone to latlng(round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2")[0]:position):lat, 5), round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount 2")[0]:position):lng, 5)).
                                    } else if RSS {
                                        set landingzone to latlng(round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position):lat, 7), round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position):lng, 7)).
                                    }
                                    else {
                                        set landingzone to latlng(round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position):lat, 5), round(body:geopositionof(Vessel(TargetOLM):partstitled("Starship Orbital Launch Mount")[0]:position):lng, 5)).
                                    }
                                    set LZsettoOLM to true.
                                    set tLZ to time:seconds.
                                }
                            }
                        }
                        set LandAtOLMisrunning to false.
                        return true.
                    }
                }
            }
            set LandAtOLMisrunning to false.
            set FlipAltitude to FlipAltitude * 1.05.
            return false.
        }
        else {
            set LandAtOLMisrunning to false.
            set FlipAltitude to FlipAltitude * 1.05.
            return false.
        }
    }
}


function ShipsInOrbit {
    list targets in shiplist.
    set ShipsInOrbitList to list().
    set b to 0.
    set t to 0.
    set OLMname to false.
    for var in LaunchSites:keys {
        if round(LaunchSites[var]:split(",")[0]:toscalar(9999), 2) = round(body:geopositionof(ship:position):lat, 2) and round(LaunchSites[var]:split(",")[1]:toscalar(9999), 2) = round(body:geopositionof(ship:position):lng, 2) {
                set OLMname to var + " OrbitalLaunchMount".
                break.
        }
    }
    if OLMname = false {
        set OLMname to "OrbitalLaunchMount".
    }
    if shiplist:length > 0 {
        for x in shiplist {
            if x:name = ship:name {
                RenameShip().
            }
            if x:name = "Booster" {
                set b to b + 1.
            }
            if x:name = OLMname {
                set t to t + 1.
            }
            if x:status = "ORBITING" and x:body = ship:body {
                if (x:name:contains("Crew") or x:name:contains("Cargo") or x:name:contains("Tanker") or x:name:contains("Depot") or x:name:contains("Starship")) and not x:type = "Debris" or x:type = "Station" {
                    if RSS and x:orbit:apoapsis < 500000 and x:orbit:periapsis > 140000 {
                        ShipsInOrbitList:add(Vessel(x:name)).
                    }
                    else if KSRSS and x:orbit:apoapsis < 250000 and x:orbit:periapsis > 90000 {
                        ShipsInOrbitList:add(Vessel(x:name)).
                    }
                    else if x:orbit:apoapsis < 150000 and x:orbit:periapsis > 70000 {
                        ShipsInOrbitList:add(Vessel(x:name)).
                    }
                }
            }
        }
    }
    if b > 0 {
        set BoosterAlreadyExists to true.
    }
    else {
        set BoosterAlreadyExists to false.
    }
    if t > 0 {
        set TowerAlreadyExists to true.
    }
    else {
        set TowerAlreadyExists to false.
    }
    return ShipsInOrbitList.
}


function RenameShip {
    for x in shiplist {
        if x:name = ship:name {
            if x:name:contains(" (s") {
                set shipindex to x:name:find(" (s").
                set shipnameonly to x:name:substring(0, shipindex).
                set shipnr to x:name:substring(shipindex + 3, 2).
                set ship:name to shipnameonly + " (S" + (shipnr:toscalar(0) + 1) + ")".
            }
            else {
                for y in range(SNStart, 10000) {
                    set ship:name to ship:name + " (S" + y + ")".
                    if x:name = ship:name {
                        set y to y + 1.
                    }
                    else {
                        break.
                    }
                }
            }
            RenameShip().
        }
    }
}


function LandingZoneFinder {
    local ipuOld is config:ipu.
    set config:ipu to 2000.
    set AvailableLandingSpots to list(true, landingzone, 1, 1, 0).
    for var in LaunchSites:keys {
        if BodyExists("Kerbin") {
            if LaunchSites[var] = setting1:text and ship:body = BODY("Kerbin") {
                set AvailableLandingSpots to list(true, landingzone, 0, 0, 0).
                break.
            }
        }
        if BodyExists("Earth") {
            if LaunchSites[var] = setting1:text and ship:body = BODY("Earth") {
                set AvailableLandingSpots to list(true, landingzone, 0, 0, 0).
                break.
            }
        }
    }
    if AvailableLandingSpots[2] = 0 and AvailableLandingSpots[3] = 0 {}
    else {
        set message1:text to "<b>Error: Landing Zone Slope too steep!</b>".
        set message1:style:textcolor to yellow.
        set message2:text to "<b>Looking for suitable Landing Zones..</b>".
        set message3:text to "<b>This may take a while..</b>".
        InhibitButtons(0, 1, 0).
        set AvailableLandingSpots to CheckSlope(0).
        set message1:text to "".
        set message2:text to "".
        set message3:text to "".
        set message1:style:textcolor to white.
        if AvailableLandingSpots[0] = true {}
        else {
            set message1:text to "<b>Suggested Landing Zone:</b>  <color=yellow>" + round(AvailableLandingSpots[1]:lat, 4) + "," + round(AvailableLandingSpots[1]:lng, 4) + "</color>".
            set message2:text to "<b>Distance:  </b><color=yellow>" + round(AvailableLandingSpots[2]) + "m away</color>      <b>Slope:  </b><color=yellow>" + round(AvailableLandingSpots[3],1) + "°</color>".
            set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
            set message3:style:textcolor to cyan.
            InhibitButtons(0, 0, 0).
            if confirm() {
                LogToFile("Flatter Landing Zone found and accepted!").
                set landingzone to AvailableLandingSpots[1].
                addons:tr:settarget(landingzone).
                SaveToSettings("Landing Coordinates", (round(landingzone:lat, 4) + "," + round(landingzone:lng, 4)):tostring).
                set setting1:text to (round(landingzone:lat, 4) + "," + round(landingzone:lng, 4)):tostring.
            }
            else {
                LogToFile("Landing Zone Finder Function cancelled").
                set message1:text to "".
                set message3:text to "".
                set LZFinderCancelled to true.
            }
        }
    }
    set config:ipu to max(ipuOld, CPUSPEED).
}


function CheckLZReachable {
    set LngLatErrorList to LngLatError().
    if ship:body:atm:sealevelpressure > 0.5 {
        if LngLatErrorList[0] > 2600 or LngLatErrorList[0] < -5400 or abs(LngLatErrorList[1]) > 2000 {
            set LandSomewhereElse to true.
            set AvailableLandingSpots to CheckSlope(1).
            wait 0.1.
            set FindNewTarget to true.
            print AvailableLandingSpots.
            set landingzone to AvailableLandingSpots[1].
            wait 0.1.
            addons:tr:settarget(landingzone).
            wait 0.1.
            HUDTEXT("New Landing Zone Found and activated!", 10, 2, 20, green, false).
            SetRadarAltitude().
        }
        LogToFile("Dense Atmo Planet Automated Landing Activated").
    }
    else if ship:body:atm:sealevelpressure < 0.5 and ship:body:atm:exists {
        if abs(LngLatErrorList[0]) > 7000 and not (RSS) or abs(LngLatErrorList[0]) > 200000 and RSS or abs(LngLatErrorList[1]) > 2500 and not (RSS) or abs(LngLatErrorList[1]) > 10000 and RSS {
            set LandSomewhereElse to true.
            set AvailableLandingSpots to CheckSlope(1).
            wait 0.1.
            set FindNewTarget to true.
            set landingzone to AvailableLandingSpots[1].
            wait 0.1.
            addons:tr:settarget(landingzone).
            wait 0.1.
            HUDTEXT("New Landing Zone Found and activated!", 10, 2, 20, green, false).
            LogToFile("New Landing Zone Found and activated!").
            SetRadarAltitude().
        }
        LogToFile("Thin Atmo Planet Automated Landing Activated").
    }
    else {
        if abs(LngLatErrorList[0]) > 1000 or abs(LngLatErrorList[1]) > 500 {
            set LandSomewhereElse to true.
            set AvailableLandingSpots to CheckSlope(1).
            wait 0.1.
            set FindNewTarget to true.
            set landingzone to AvailableLandingSpots[1].
            wait 0.1.
            addons:tr:settarget(landingzone).
            wait 0.1.
            HUDTEXT("New Landing Zone Found and activated!", 10, 2, 20, green, false).
            SetRadarAltitude().
        }
        LogToFile("Automated Landing Activated").
    }
    set runningprogram to "Landing".
}


function updateManeuver {
    if not ManeuverPageIsRunning {
        set ManeuverPageIsRunning to true.
        if time:seconds > prevTargetFindingTime + 5 {
            list targets in targetlist.
            if targetlist:length > 0 {
                TargetPicker:clear().
                set TargetPicker:options to list("<color=grey><b>Select Target</b></color>").
                for x in targetlist {
                    if x:status = "ORBITING" and x:distance < 10000 {
                        TargetPicker:addoption(x:name).
                        set TargetPicker:index to 1.
                    }
                }
            }
            set prevTargetFindingTime to time:seconds.
        }
        if hastarget and TargetSelected and ManeuverPicker:text = "<b><color=white>Auto-Dock</color></b>" {
            set maneuver3label1:text to "<b>Distance:  </b><color=yellow>" + round(target:distance, 2) + "m</color>".
            set maneuver3label2:text to "<b>Rel. Velocity:  </b><color=yellow>" + round((target:velocity:orbit - ship:velocity:orbit):mag, 2) + "m/s</color>".
            set maneuver3label3:text to "".
        }
        else if hastarget and ManeuverPicker:text = "<b><color=white>Align Planes</color></b>" {
            set maneuver2label1:text to "<b>Target:  </b><color=yellow>" + target:name + "</color>".
            set maneuver3label1:text to "<b>Target Orbit:  </b>" + round(target:apoapsis / 1000, 1) + "km x " + round(target:periapsis / 1000, 1) + "km".
            set maneuver3label2:text to "<b>                        Rel. Inclination:  </b><color=yellow>" + round(relative_inc(ship:orbit, target:orbit), 2) + "°</color>".
            set maneuver3label3:text to "".
        }
        set ManeuverPageIsRunning to false.
    }
}


function PerformBurn {
    local mST is steeringManager:maxstoppingtime.
    local pitchKd is steeringManager:pitchpid:kd.
    local yawKd is steeringManager:yawpid:kd.
    set steeringManager:maxstoppingtime to mST/2.
    set steeringManager:pitchpid:kd to pitchKd/2.
    set steeringManager:yawpid:kd to yawKd/2.
    parameter Burntime, ProgradeVelocity, NormalVelocity, RadialVelocity, BurnType.
    set config:ipu to CPUSPEED.
    set textbox:style:bg to "starship_img/starship_main_square_bg".
    set SingleEngineDeOrbitBurn to false.
    if BurnTime:istype("TimeStamp") {
        if BurnType = "Execute" {}
        else {
            set burn to node(BurnTime, 0, NormalVelocity, ProgradeVelocity).
            add burn.
        }
        set burnstarttime to BurnTime.
    }
    else {
        if BurnType = "Execute" {}
        else {
            set burn to node(timespan(BurnTime), 0, NormalVelocity, ProgradeVelocity).
            add burn.
        }
        set burnstarttime to timestamp(time:seconds + BurnTime).
    }
    if burnstarttime - 1 < timestamp(time:seconds) {
        ShowHomePage().
        LogToFile("Stopping De-Orbit Burn due to wrong orientation").
        set textbox:style:bg to "starship_img/starship_main_square_bg".
        set message1:text to "<b>Burn Cancelled.</b>".
        set message1:style:textcolor to yellow.
        set message2:text to "<b>Planned Burn is too close to perform..</b>".
        set message2:style:textcolor to yellow.
        wait 3.
        ClearInterfaceAndSteering().
        return.
    }
    lock deltaV to nextnode:deltav:mag.
    if deltaV < rcsRaptorBoundary and deltaV / (RCSThrust / ship:mass) < RCSBurnTimeLimit {
        lock MaxAccel to RCSThrust / ship:mass.
        set UseRCSforBurn to true.
    }
    else {
        set UseRCSforBurn to false.
        if not SHipType:contains("SN") lock MaxAccel to (VACEngines[0]:possiblethrust * NrOfVacEngines) / ship:mass.
        else set UseRCSforBurn to true.
    }
    if BurnType = "DeOrbit" {
        set SingleEngineDeOrbitBurn to true.
        set UseRCSforBurn to false.
        lock MaxAccel to SLEngines[DeOrbitEngNr]:possiblethrust / ship:mass.
    }
    lock BurnAccel to min(19.62, MaxAccel).
    lock BurnDuration to deltaV / BurnAccel.
    ShowHomePage().
    set runningprogram to "Input".
    if BurnType = "Execute" {
        set message1:text to "<b>Execute Custom Burn:</b>".
        if UseRCSforBurn {
            set message2:text to "<b>@:</b>  <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b>  <color=yellow>" + round(DeltaV, 1) + "m/s</color>   <b><color=magenta>(RCS Thrusters)</color></b>".
        }
        else {
            set message2:text to "<b>@:</b>  <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b>  <color=yellow>" + round(DeltaV, 1) + "m/s</color>   <b><color=magenta>(VAC Engines)</color></b>".
        }
    }
    else if defined AltitudeOverLZ and BurnType = "DeOrbit" {
        set message1:text to "<size=19><b>Suggested De-Orbit Burn to Point OVHD LZ:</b></size>".
        set message2:text to "<size=19><b>@:</b>  <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b>  <color=yellow>" + round(DeltaV, 1) + "m/s</color>   <b>Alt over LZ:</b>  <color=yellow>" + round(AltitudeOverLZ/1000, 1) + "km</color></size>".
    }
    else if BurnType = "DeOrbit" {
        set message1:text to "<b>Suggested De-Orbit Burn:</b>".
        for var in LaunchSites:keys {
            if BodyExists("Kerbin") {
                if LaunchSites[var] = setting1:text and ship:body = BODY("Kerbin") {
                    set message2:text to "<b>@:</b> <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b> <color=yellow>" + round(DeltaV, 1) + "m/s</color>   <b>LZ: <color=green>" + var +  "</color></b>".
                    break.
                }
                set message2:text to "<b>@:</b> <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b> <color=yellow>" + round(DeltaV, 1) + "m/s</color>   <b>LZ:</b> <size=17><color=yellow>" + landingzone:lat + "," + landingzone:lng + "</color></size>".
            }
            if BodyExists("Earth") {
                if LaunchSites[var] = setting1:text and ship:body = BODY("Earth") {
                    set message2:text to "<b>@:</b> <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b> <color=yellow>" + round(DeltaV, 1) + "m/s</color>   <b>LZ: <color=green>" + var +  "</color></b>".
                    break.
                }
                set message2:text to "<b>@:</b> <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b> <color=yellow>" + round(DeltaV, 1) + "m/s</color>   <b>LZ:</b> <size=17><color=yellow>" + landingzone:lat + "," + landingzone:lng + "</color></size>".
            }
        }
    }
    else if BurnType = "Circ"{
        set message1:text to "<b>Circularize at Altitude:</b>  <color=yellow>" + round(((positionat(ship, burnstarttime) - ship:body:position):mag - ship:body:radius) / 1000, 1) + "km</color>".
        set message2:text to "<b>@:</b>  <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b>  <color=yellow>" + round(DeltaV, 1) + "m/s</color>".
    }
    else if BurnType = "Align"{
        set message1:text to "<b>Align to Plane of:</b>  <color=yellow>" + target:name + "</color>".
        set message2:text to "<b>@:</b>  <color=yellow>" + burnstarttime:hour + ":" + burnstarttime:minute + ":" + burnstarttime:second + "<b>UT</b></color>   <b>ΔV:</b>  <color=yellow>" + round(DeltaV, 1) + "m/s</color>".
    }
    set message3:style:textcolor to cyan.
    set message3:text to "<b>Execute <color=white>or</color> Cancel?</b>".
    InhibitButtons(0, 0, 0).
    if confirm() {
        if not hasnode {
            ShowHomePage().
            LogToFile("Stopping De-Orbit Burn due to loss of node").
            set textbox:style:bg to "starship_img/starship_main_square_bg".
            set message1:text to "<b>Burn Cancelled.</b>".
            set message1:style:textcolor to yellow.
            set message2:text to "<b>Maneuver Node was lost..</b>".
            set message2:style:textcolor to yellow.
            set message3:text to "".
            InhibitButtons(0,1,1).
            wait 3.
            ClearInterfaceAndSteering().
            return.
        }
        if nextnode:eta < 0.5 * BurnDuration + 10 {
            ShowHomePage().
            LogToFile("Stopping De-Orbit Burn due to wrong orientation").
            set textbox:style:bg to "starship_img/starship_main_square_bg".
            set message1:text to "<b>Burn Cancelled.</b>".
            set message1:style:textcolor to yellow.
            set message2:text to "<b>Planned Burn is too close to perform..</b>".
            set message2:style:textcolor to yellow.
            set message3:text to "".
            InhibitButtons(0,1,1).
            wait 3.
            ClearInterfaceAndSteering().
            return.
        }
        LogToFile("Re-orienting for Burn").
        InhibitButtons(1, 1, 0).
        ShowButtons(0).
        ShutDownAllEngines().
        if not (KUniverse:activevessel = vessel(ship:name)) {
            set KUniverse:activevessel to vessel(ship:name).
        }
        set message3:style:textcolor to white.
        set runningprogram to "Standby for Burn".
        HideEngineToggles(1).
        if defined Nose {
            if ShipType:contains("Block1") and not ShipType:contains("EXP") 
                HeaderTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            else
                Nose:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        }
        Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        if ship:partsnamed("FNB.BL2.LOX"):length > 0 or ship:partsnamed("FNB.BL3.LOX"):length > 0 {
            sCMNTank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
            sCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 75).
        }
        sas off.
        if SingleEngineDeOrbitBurn {
            set OffsetAngle to vang(ship:position - SLEngines[DeOrbitEngNr]:position, facing:forevector).
            lock BVec to nextnode:burnvector * AngleAxis(OffsetAngle, up:vector).
            if SLEngines[DeOrbitEngNr]:hassuffix("activate") SLEngines[DeOrbitEngNr]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
            if SLEngines[DeOrbitEngNr]:hassuffix("activate") SLEngines[DeOrbitEngNr]:getmodule("ModuleSEPRaptor"):setfield("actuate limit", 100 * OffsetAngle / slActuateTravel(SLEngines[DeOrbitEngNr]:getmodule("ModuleSEPRaptor"))).
            if DeOrbitEngNr = 0 set DeOrbitRoll to 0.
            else if DeOrbitEngNr = 1 set DeOrbitRoll to -120.
            else if DeOrbitEngNr = 2 set DeOrbitRoll to 120.
        }
        else {
            lock BVec to nextnode:burnvector.
        }
        if BurnType = "DeOrbit" {
            lock steering to lookdirup(BVec, AngleAxis(DeOrbitRoll, BVec)*north:vector).
        }
        else {
            lock steering to lookdirup(BVec, facing:topvector).
        }
        set bTime to time:seconds + 9999.
        if SingleEngineDeOrbitBurn when time:seconds > bTime - 1.6 then {
            if DeOrbitEngNr = 1 {
                if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
                if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
            } else if DeOrbitEngNr = 2 {
                if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
                if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
            } else if DeOrbitEngNr = 0 {
                if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
                if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleSEPRaptor"):doaction("enable actuate out", true).
            }
        }
        until time:seconds > bTime or cancelconfirmed and not ClosingIsRunning {
            if hasnode {
                set bTime to time:seconds + nextnode:eta - 0.5 * BurnDuration.
            }
            else {
                set cancelconfirmed to true.
            }
            if vAng(nextNode:burnvector,facing:forevector) < 45 TimeWarp(bTime, 55).
            else if vAng(nextNode:burnvector,facing:forevector) < 90 TimeWarp(bTime, 65).
            else TimeWarp(bTime, 70).
            set message1:text to "<b>Starting Burn in:</b>  " + timeSpanCalculator(nextnode:eta - 0.5 * BurnDuration).
            set message2:text to "<b>Target Attitude:</b>    Burnvector".
            set message3:text to "<b>Burn Duration:</b>      " + round(BurnDuration) + "s".
            BackGroundUpdate().
        }
        if hasnode {
            if vang(BVec, ship:facing:forevector) < 15 and cancelconfirmed = false or vang(-BVec, ship:facing:forevector) < 15 and cancelconfirmed = false and BurnType = "DeOrbit" and UseRCSforBurn {
                LogToFile("Starting Burn").
                set runningprogram to "Performing Burn".
                set EngineFail to false.
                if UseRCSforBurn {}
                else if SingleEngineDeOrbitBurn {
                    if SLEngines[DeOrbitEngNr]:hassuffix("activate") SLEngines[DeOrbitEngNr]:activate.
                }
                else {
                    set quickengine3:pressed to true.
                }
                until vdot(facing:forevector, nextnode:deltav) < 0 and not (BurnType = "DeOrbit" and UseRCSforBurn) or vdot(-facing:forevector, nextnode:deltav) < 0 and BurnType = "DeOrbit" and UseRCSforBurn or cancelconfirmed = true and not ClosingIsRunning {
                    BackGroundUpdate().
                    if vang(facing:forevector, BVec) < 10 {
                        if UseRCSforBurn {
                            rcs on.
                            set ship:control:translation to v(0, 0, 1).
                            set ship:control:rotation to v(0, 0, 0).
                        }
                        else {
                            //lock throttle to min(nextnode:deltav:mag / MaxAccel, BurnAccel / MaxAccel).
                            lock throttle to max(min(nextnode:deltav:mag / MaxAccel, BurnAccel / MaxAccel), 0.12).
                        }
                    }
                    if shipThrust < 20 and throttle > 0.5 and time:seconds > bTime + 0.8 {
                        set EngineFail to true.
                        set cancelconfirmed to true.
                    }
                    if nextnode:deltav:mag > 5 {
                        lock steering to lookdirup(BVec, ship:facing:topvector).
                    }
                    else {
                        lock steering to "kill".
                    }
                    if kuniverse:timewarp:warp > 0 {
                        set kuniverse:timewarp:warp to 0.
                    }
                    set message1:text to "<b>Performing Burn..</b>".
                    set message3:text to "<b>Burn Duration:</b>      " + round(BurnDuration) + "s".
                }
                if UseRCSforBurn {
                    rcs off.
                    set ship:control:translation to v(0, 0, 0).
                    set ship:control:rotation to v(0, 0, 0).
                }
                else if SingleEngineDeOrbitBurn {
                    if SLEngines[DeOrbitEngNr]:hassuffix("activate") SLEngines[DeOrbitEngNr]:shutdown.
                    set deorbited to true.
                }
                else {
                    set quickengine3:pressed to false.
                }
                if cancelconfirmed and EngineFail {
                    set message1:text to "<b><color=red>Engine ("+DeOrbitEngNr+") Failed, try again!</color></b>".
                    set message2:text to "<b>Different Engine will be used</b>".
                    set message3:text to "".
                    wait 4.
                }
                remove nextnode.
                sas on.
                lock throttle to 0.
                unlock steering.
                HideEngineToggles(0).
                rcs off.
                LogToFile("Stopping Burn").
                ClearInterfaceAndSteering().
            }
            else if not cancelconfirmed {
                remove nextnode.
                lock throttle to 0.
                unlock steering.
                unlock throttle.
                sas on.
                HideEngineToggles(0).
                ShowHomePage().
                LogToFile("Stopping Burn due to wrong orientation").
                set message1:text to "<b>Burn Cancelled.</b>".
                set message1:style:textcolor to yellow.
                set message2:text to "<b>Incorrect orientation or stopped..</b>".
                set message2:style:textcolor to yellow.
                set message3:text to "".
                InhibitButtons(0,1,1).
                wait 3.
                ClearInterfaceAndSteering().
            }
            else {
                HideEngineToggles(0).
                lock throttle to 0.
                set kuniverse:timewarp:warp to 0.
                rcs off.
                sas on.
                LogToFile("Stopping Burn due to user cancellation").
                ClearInterfaceAndSteering().
            }
        }
        else {
            lock throttle to 0.
            rcs off.
            sas on.
            HideEngineToggles(0).
            LogToFile("Stopping Burn due to loss of node").
            ClearInterfaceAndSteering().
        }
    }
    else {
        LogToFile("User cancelled Burn").
        ClearInterfaceAndSteering().
    }
    if SLEngines[DeOrbitEngNr]:hassuffix("activate") SLEngines[DeOrbitEngNr]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
    if SLEngines[DeOrbitEngNr]:hassuffix("activate") SLEngines[DeOrbitEngNr]:getmodule("ModuleSEPRaptor"):setfield("actuate limit", 100).
    if DeOrbitEngNr = 1 {
        if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
        if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
    } else if DeOrbitEngNr = 2 {
        if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
        if SLEngines[0]:hassuffix("activate") SLEngines[0]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
    } else if DeOrbitEngNr = 0 {
        if SLEngines[2]:hassuffix("activate") SLEngines[2]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
        if SLEngines[1]:hassuffix("activate") SLEngines[1]:getmodule("ModuleSEPRaptor"):doaction("disable actuate out", true).
    }
    if SingleEngineDeOrbitBurn {
        if SingleEngineDeOrbitBurn and DeOrbitEngNr = 1 set DeOrbitEngNr to 2.
        else if SingleEngineDeOrbitBurn and DeOrbitEngNr = 2 set DeOrbitEngNr to 0.
    }
    unlock BVec.
    set steeringManager:maxstoppingtime to mST.
    set steeringManager:pitchpid:kd to pitchKd.
    set steeringManager:yawpid:kd to yawKd.
}


function SetInterfaceLocation {
    if KUniverse:activevessel = vessel(ship:name) or BoosterExists() {
        if ShipIsDocked and ShipType = "Tanker" and not (LaunchButtonIsRunning) {
            set g:y to 100 + 250.
        }
        else {
            set g:y to 100.
        }
    }
    else if LaunchButtonIsRunning or ship:status = "LANDED" or ship:status = "PRELAUNCH" or ship:status = "SUB_ORBITAL" {
        set g:y to 100.
    }
    else {
        set g:y to 100 + 250.
    }
}


function BoosterExists {
    list targets in shiplist.
    set ShipsInOrbitList to list().
    if shiplist:length > 0 {
        for x in shiplist {
            if x:status = "SUB_ORBITAL" or x:status = "FLYING" {
                if x:name:contains("Booster") {
                    return true.
                }
            }
        }
    }
    return false.
}


FUNCTION launchWindow {
    PARAMETER target.
    parameter iteration.

    clearscreen.
    if iteration > 31 {
        set launchWindowList to list(-1,0,0).
        return.
    }

    if LaunchIntoLAN {
        set SimOrbit to createorbit(max(ship:geoposition:lat + 0.001, target:orbit:inclination), target:orbit:eccentricity, target:orbit:semimajoraxis, target:orbit:lan, target:orbit:argumentofperiapsis, target:orbit:meananomalyatepoch, target:orbit:epoch, ship:body).
        local INC is SimOrbit:inclination.
        local LAN is SimOrbit:lan.
        set Nt to V(0,1,0) * ANGLEAXIS(-INC, ANGLEAXIS(-LAN, V(0,1,0)) * SOLARPRIMEVECTOR).
    }
    else {
        set Nt to VCRS(TARGET:VELOCITY:OBT, TARGET:POSITION-BODY:POSITION):NORMALIZED.
    }
    LOCAL R0 IS SHIP:POSITION-BODY:POSITION.
    LOCAL Rh IS VXCL(BODY:ANGULARVEL, R0).
    LOCAL Rv IS R0-Rh.
    LOCAL Ph IS VCRS(BODY:ANGULARVEL:NORMALIZED, Rh).
    LOCAL A  IS Nt * Rh.
    LOCAL B  IS Nt * Ph.
    LOCAL C  IS -Nt * Rv.
    LOCAL ARG IS C/SQRT(A^2+B^2).
    IF ABS(ARG) > 1 {
        print "no match possible".
        if LaunchIntoLAN {
            set launchWindowList to list(-2,0,0).
            return.
        }
        set LaunchIntoLAN to true.
        return launchWindow(target, 0).
    }
    LOCAL phi IS ARCTAN2(B,A).
    LOCAL theta1 IS MOD(360+ARCCOS(ARG)+PHI,360).
    LOCAL theta2 IS MOD(360-ARCCOS(ARG)+PHI,360).
    LOCAL next_launch_angle IS MIN(theta1,theta2).
    LOCAL time_to_next_launch IS next_launch_angle/(BODY:ANGULARVEL:MAG * CONSTANT:RADTODEG) + iteration * body:rotationperiod - RendezvousOrbitLeadFactor * abs(target:orbit:inclination / 90) * LaunchTimeSpanInSeconds.

    local DegreesToRendezvous to 360 * cos(target:orbit:inclination) * 0.5 * LaunchTimeSpanInSeconds / target:orbit:period.
    local IdealLaunchTargetShipsLongitude to mod(ship:geoposition:lng - DegreesToRendezvous, 360).

    if hastarget and TargetShip = 0 {
        if LaunchIntoLAN {
            set launchWindowList to list(time_to_next_launch, SimOrbit:inclination).
        }
        else {
            set launchWindowList to list(time_to_next_launch, target:orbit:inclination).
        }
    }
    else {
        local LngAtNode to mod(body:geopositionof(positionat(target, time:seconds + time_to_next_launch)):lng - time_to_next_launch / body:rotationperiod * 360, 360).

        if LngAtNode > 180 {
            set LngAtNode to LngAtNode - 360.
        }
        if LngAtNode < -180 {
            set LngAtNode to LngAtNode + 360.
        }

        local NodeAngle to mod(IdealLaunchTargetShipsLongitude - LngAtNode, 360).

        print "Iteration: " + iteration.
        print "Ideal Degrees: " + round(DegreesToRendezvous, 1).
        print "Target LNG at Launch: " + round(IdealLaunchTargetShipsLongitude, 1) + "  --->  " + round(IdealLaunchTargetShipsLongitude + 2 * DegreesToRendezvous, 1).
        print "Predicted LNG at Launch: " + round(LngAtNode, 1).
        print "Launch Lead Angle: " + round(-NodeAngle, 1).
        print "Launch on Node: " + round(time_to_next_launch) + "s".
        print "Node Time: " + timestamp(time:seconds + time_to_next_launch):full.
        print " ".
        set DegreesToRendezvous to -DegreesToRendezvous.

        if NodeAngle < -0.5 and NodeAngle > 2 * DegreesToRendezvous and time_to_next_launch > 20 {
            set launchWindowList to list(time_to_next_launch, target:orbit:inclination).
        }
        else {
            launchWindow(target, iteration + 1).
            return.
        }
    }
}


function normal {
    parameter obt_in.
    local lan is obt_in:lan.
    local inc is obt_in:inclination.
    local an_nrm is lookdirup(solarprimevector, V(0,1,0)) * R(0, -lan, -inc).
    return an_nrm:topvector.
}


function relative_asc_node {
    parameter ref_obt, test_obt.
    return vcrs(normal(test_obt), normal(ref_obt)):normalized.
}


function relative_inc {
    parameter ref_obt, test_obt.
    return vang(normal(test_obt), normal(ref_obt)).
}


function SetLoadDistances {
    parameter shp.
    parameter distance.

    if distance = "default" {
        set shp:loaddistance:flying:unload to 22500.
        set shp:loaddistance:flying:load to 2250.
        wait 0.001.
        set shp:loaddistance:flying:pack to 25000.
        set shp:loaddistance:flying:unpack to 2000.
        wait 0.001.
        set shp:loaddistance:suborbital:unload to 15000.
        set shp:loaddistance:suborbital:load to 2250.
        wait 0.001.
        set shp:loaddistance:suborbital:pack to 10000.
        set shp:loaddistance:suborbital:unpack to 700.
        wait 0.001.
        set shp:loaddistance:orbit:unload to 2500.
        set shp:loaddistance:orbit:load to 2250.
        wait 0.001.
        set shp:loaddistance:orbit:pack to 550.
        set shp:loaddistance:orbit:unpack to 400.
        wait 0.001.
    }
    else {
        set shp:loaddistance:flying:unload to distance.
        set shp:loaddistance:flying:load to distance - 5000.
        wait 0.001.
        set shp:loaddistance:flying:pack to distance - 2500.
        set shp:loaddistance:flying:unpack to distance - 10000.
        wait 0.001.
        set shp:loaddistance:suborbital:unload to distance.
        set shp:loaddistance:suborbital:load to distance - 5000.
        wait 0.001.
        set shp:loaddistance:suborbital:pack to distance - 2500.
        set shp:loaddistance:suborbital:unpack to distance - 10000.
        wait 0.001.
        set shp:loaddistance:orbit:unload to distance.
        set shp:loaddistance:orbit:load to distance - 5000.
        wait 0.001.
        set shp:loaddistance:orbit:pack to distance - 2500.
        set shp:loaddistance:orbit:unpack to distance - 10000.
        wait 0.001.
        set shp:loaddistance:prelaunch:unload to distance.
        set shp:loaddistance:prelaunch:load to distance - 250.
        wait 0.001.
        set shp:loaddistance:prelaunch:pack to distance - 500.
        set shp:loaddistance:prelaunch:unpack to distance - 750.
    }
}



function VehicleSelfCheck {
    
}


function Timewarp {
    parameter GoalTime.
    parameter BufferTime.
    //clearscreen.
    //print "countdown: " + round(GoalTime - time:seconds).

    if STOCK {
        if GoalTime - time:seconds < 3600 * 24 and kuniverse:timewarp:warp = 7 {
            set kuniverse:timewarp:warp to 6.
        }
        if GoalTime - time:seconds < 3600 * 6 and kuniverse:timewarp:warp > 6 {
            set kuniverse:timewarp:warp to 6.
        }
        if GoalTime - time:seconds < 3600 * 3 and kuniverse:timewarp:warp > 5 {
            set kuniverse:timewarp:warp to 5.
        }
        if GoalTime - time:seconds < 3600 * 0.25 and kuniverse:timewarp:warp > 4 {
            set kuniverse:timewarp:warp to 4.
        }
        if GoalTime - time:seconds < 180 and kuniverse:timewarp:warp > 2 {
            set kuniverse:timewarp:warp to 2.
        }
        if GoalTime - time:seconds < 60 and kuniverse:timewarp:warp > 1 {
            set kuniverse:timewarp:warp to 1.
        }
        if GoalTime - time:seconds < 15 + BufferTime {
            if kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
            }
            if not (ship:status = "PRELAUNCH") {
                rcs on.
            }
        }
        else {
            rcs off.
        }
    }
    else if KSRSS {
        if GoalTime - time:seconds < 3600 * 24 and kuniverse:timewarp:warp = 7 {
            set kuniverse:timewarp:warp to 6.
        }
        if GoalTime - time:seconds < 3600 * 6 and kuniverse:timewarp:warp > 6 {
            set kuniverse:timewarp:warp to 6.
        }
        if GoalTime - time:seconds < 3600 * 3 and kuniverse:timewarp:warp > 5 {
            set kuniverse:timewarp:warp to 5.
        }
        if GoalTime - time:seconds < 3600 * 0.25 and kuniverse:timewarp:warp > 4 {
            set kuniverse:timewarp:warp to 4.
        }
        if GoalTime - time:seconds < 120 and kuniverse:timewarp:warp > 2 {
            set kuniverse:timewarp:warp to 2.
        }
        if GoalTime - time:seconds < 60 and kuniverse:timewarp:warp > 1 {
            set kuniverse:timewarp:warp to 1.
        }
        if GoalTime - time:seconds < 15 + BufferTime {
            if kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
            }
            if not (ship:status = "PRELAUNCH") {
                rcs on.
            }
        }
        else {
            rcs off.
        }
    }
    else {
        if kuniverse:timewarp:warp > 6 {
            set kuniverse:timewarp:warp to 6.
        }
        if GoalTime - time:seconds < 3600 * 24 * 12.5 and kuniverse:timewarp:warp > 5 {
            set kuniverse:timewarp:warp to 5.
        }
        if GoalTime - time:seconds < 3600 * 24 * 1.5 and kuniverse:timewarp:warp > 4 {
            set kuniverse:timewarp:warp to 4.
        }
        if GoalTime - time:seconds < 3600 * 3 and kuniverse:timewarp:warp > 3 {
            set kuniverse:timewarp:warp to 3.
        }
        if GoalTime - time:seconds < 3600 * 0.25 and kuniverse:timewarp:warp > 2 {
            set kuniverse:timewarp:warp to 2.
        }
        if GoalTime - time:seconds < 90 and kuniverse:timewarp:warp > 1 {
            set kuniverse:timewarp:warp to 1.
        }
        if GoalTime - time:seconds < 15 + BufferTime {
            if kuniverse:timewarp:warp > 0 {
                set kuniverse:timewarp:warp to 0.
            }
            if not (ship:status = "PRELAUNCH") {
                rcs on.
            }
        }
        else {
            rcs off.
        }
    }
}


function CheckFullTanks {
    if Boosterconnected {
        set LowCargoMass to false.
        set FullTanks to true.
        local amount to 0.
        local cap to 0.
        set missingStuffWhere to "".
        set missingStuffWhat to "".
        if not (ShipType = "Depot") and not (ShipType = "Expendable") and not (ShipType = "Block1CargoExp") and not (ShipType = "Block1Exp") and not (ShipType = "Block1PEZExp") {
            for res in HeaderTank:resources {
                if res:amount < res:capacity - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") {
                    set res:enabled to true.
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "Header|".
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else {
                    set res:enabled to false.
                }
            }
        }
        if ShipType:contains("Tanker") {
            for res in Nose:resources {
                if res:amount < res:capacity - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "TnkNose|".
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                }
            }
        }
        for res in Tank:resources {
            if res:amount < res:capacity - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and not ShipType = "Block1" and not ShipType = "Block1Cargo" and not ShipType = "Block1PEZ" and not ShipType = "Cargo" {
                set FullTanks to false.
                set missingStuffWhere to missingStuffWhere + "sMain|".
                set amount to amount + res:amount.
                set cap to cap + res:capacity.
            } else {
                for res2 in BoosterCore[0]:resources {
                    if res2:name = "Oxidizer" or res2:name = "LqdMethane" {
                        set res2:enabled to true.
                    }
                }
                if BoosterType:contains("Block3") {
                    for res2 in bLOXTank[0]:resources {
                        if res2:name = "Oxidizer" {
                            set res2:enabled to true.
                        }
                    }
                    for res2 in bCH4Tank[0]:resources {
                        if res2:name = "LqdMethane" {
                            set res2:enabled to true.
                        }
                    }
                    if SHIP:PARTSNAMED("Block.3.AFT"):length > 0 
                        for res2 in HSR[0]:resources {
                            if res2:name = "LqdMethane" {
                                set res2:enabled to true.
                            }
                        }
                    else if SHIP:PARTSNAMED("FNB.BL3.BOOSTERAFT"):length > 0 
                        for res2 in bFWDDome[0]:resources {
                            if res2:name = "LqdMethane" {
                                set res2:enabled to true.
                            }
                        }
                    
                }
            }
        }

        

        if SHIP:PARTSNAMED("SEP.23.BOOSTER.INTEGRATED"):length > 0 and FullTanks {
            for res in BoosterCore[0]:resources {
                if res:amount < res:capacity - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass > 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bOldHigh|".
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if res:amount < res:capacity * 0.9 - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass <= 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bOldLow|".
                    set LowCargoMass to true.
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if ShipType = "Block1" or ShipType = "Cargo" or ShipType = "Block1Cargo" or ShipType = "Block1CargoExp" or ShipType = "Block1PEZExp" or ShipType = "Block1PEZ" {
                    for res2 in Tank:resources {
                        if res2:amount < res2:capacity - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass > 16000 {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainHigh|".
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else if res2:amount < res2:capacity * 0.9 - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass <= 16000 {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainLow|".
                            set LowCargoMass to true.
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to true.
                                }
                            }
                        }
                    }
                }
            }
        }

        if SHIP:PARTSNAMED("SEP.25.BOOSTER.CORE"):length > 0 and FullTanks {
            for res in BoosterCore[0]:resources {
                if res:amount < res:capacity - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass > 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bNewHigh|".
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if res:amount < res:capacity * 0.9 - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass <= 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bNewLow|".
                    set LowCargoMass to true.
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if ShipType = "Block1" or ShipType = "Cargo" or ShipType = "Block1Cargo" or ShipType = "Block1CargoExp" or ShipType = "Block1PEZExp" or ShipType = "Block1PEZ" {
                    for res2 in Tank:resources {
                        if res2:amount < res2:capacity - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass > 16000 {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainHigh|".
                            set missingStuffWhat to missingStuffWhat + res2:name.
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else if res2:amount < res2:capacity * 0.9 - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass <= 16000 {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainLow|".
                            set missingStuffWhat to missingStuffWhat + res2:name.
                            set LowCargoMass to true.
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to true.
                                }
                            }
                        }
                    }
                }
            }
        }

        if SHIP:PARTSNAMED("FNB.BL3.BOOSTERLOX"):length > 0 and FullTanks {
            set BoosterResourcesSTEP to BoosterCore[0]:resources.
            BoosterResourcesSTEP:add(bLOXTank[0]:resources). 
            BoosterResourcesSTEP:add(bCH4Tank[0]:resources).
            BoosterResourcesSTEP:add(bCMNDome[0]:resources).
            set BoosterResources to list().
            for StepRes in BoosterResourcesSTEP {
                if StepRes:istype("List") {
                    for resStep in StepRes {
                        BoosterResources:add(resStep).
                    }
                }
                else BoosterResources:add(StepRes).
            }
            for res in BoosterResources {
                if res:amount < res:capacity - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass > 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bNewHigh|".
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if res:amount < res:capacity * 0.9 - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass <= 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bNewLow|".
                    set LowCargoMass to true.
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if ShipType = "Block1" or ShipType = "Cargo" or ShipType = "Block1Cargo" or ShipType = "Block1CargoExp" or ShipType = "Block1PEZExp" or ShipType = "Block1PEZ" {
                    for res2 in Tank:resources {
                        if res2:amount < res2:capacity - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass > 16000 {
                            for res3 in BoosterResources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainHigh|".
                            set missingStuffWhat to missingStuffWhat + res2:name.
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else if res2:amount < res2:capacity * 0.9 - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass <= 16000 {
                            for res3 in BoosterResources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainLow|".
                            set missingStuffWhat to missingStuffWhat + res2:name.
                            set LowCargoMass to true.
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else {
                            for res3 in BoosterResources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to true.
                                }
                            }
                        }
                    }
                }
            }
        }

        if SHIP:PARTSNAMED("FNB.BL3.BOOSTER"):length > 0 and FullTanks {
            for res in BoosterCore[0]:resources {
                if res:amount < res:capacity - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass > 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bNewHigh|".
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if res:amount < res:capacity * 0.9 - 1 and not (res:name = "ElectricCharge") and not (res:name = "SolidFuel") and not (res:name = "SpareParts") and CargoMass <= 24000 {
                    set FullTanks to false.
                    set missingStuffWhere to missingStuffWhere + "bNewLow|".
                    set LowCargoMass to true.
                    set amount to amount + res:amount.
                    set cap to cap + res:capacity.
                } else if ShipType = "Block1" or ShipType = "Cargo" or ShipType = "Block1Cargo" or ShipType = "Block1CargoExp" or ShipType = "Block1PEZExp" or ShipType = "Block1PEZ" {
                    for res2 in Tank:resources {
                        if res2:amount < res2:capacity - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass > 16000 {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainHigh|".
                            set missingStuffWhat to missingStuffWhat + res2:name.
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else if res2:amount < res2:capacity * 0.9 - 1 and not (res2:name = "ElectricCharge") and not (res2:name = "SolidFuel") and not (res2:name = "SpareParts") and CargoMass <= 16000 {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to false.
                                }
                            }
                            set FullTanks to false.
                            set missingStuffWhere to missingStuffWhere + "V1MainLow|".
                            set missingStuffWhat to missingStuffWhat + res2:name.
                            set LowCargoMass to true.
                            set amount to amount + res2:amount.
                            set cap to cap + res2:capacity.
                        } else {
                            for res3 in BoosterCore[0]:resources {
                                if res3:name = "Oxidizer" or res3:name = "LqdMethane" {
                                    set res3:enabled to true.
                                }
                            }
                        }
                    }
                }
            }
        }

        set totalfuel to amount.
        set totalcap to cap.
        //print round(totalfuel) + "/" + round(totalcap).
        return FullTanks.
    }
}


function Refuel {
    if OnOrbitalMount {
        if not (Refueling) and not (CheckFullTanks) {
            set Refueling to true.
            Droppriority().
            sendMessage(Processor(volume("OrbitalLaunchMount")), "ToggleReFueling,true").
            set tower11button4:text to "<b><color=cyan>FUEL</color></b>".
            if BoosterCore:length > 0 and not BoosterType:contains("Block3") {
                BoosterCore[0]:getmodule("ModuleToggleCrossfeed"):DoAction("enable crossfeed", true).
                HSR[0]:getmodule("ModuleToggleCrossfeed"):DoAction("enable crossfeed", true).
            }
            Until CheckFullTanks() or not (Refueling) {
                set message1:text to "<b>Loading LqdMethane and Lqd Oxygen..</b>".
                set message2:text to "<b>Progress: </b>" + round(100 * (totalfuel / totalcap), 1) + "%".
                if CargoMass < 24 {
                    set message3:text to "Low Cargo mass detected, Loading to 90%...".
                }
                
                BackGroundUpdate().
            }
            set Refueling to false.
            sendMessage(Processor(volume("OrbitalLaunchMount")), "ToggleReFueling,false").
            set message1:text to "".
            set message2:text to "".
            set tower11button4:text to "<b>FUEL</b>".
            if BoosterCore:length > 0 and not BoosterType:contains("Block3") {
                BoosterCore[0]:getmodule("ModuleToggleCrossfeed"):DoAction("disable crossfeed", true).
                HSR[0]:getmodule("ModuleToggleCrossfeed"):DoAction("disable crossfeed", true).
            }
        }
        else {
            set Refueling to false.
            sendMessage(Processor(volume("OrbitalLaunchMount")), "ToggleReFueling,false").
            set message1:text to "".
            set message2:text to "".
            set Refueling to false.
            set tower11button4:text to "<b>FUEL</b>".
            if BoosterCore:length > 0 and not BoosterType:contains("Block3") {
                BoosterCore[0]:getmodule("ModuleToggleCrossfeed"):DoAction("disable crossfeed", true).
                HSR[0]:getmodule("ModuleToggleCrossfeed"):DoAction("disable crossfeed", true).
            }
        }
    }
}


function ToggleHeaderTank {
    parameter bool.
    if defined HeaderTank {
        for res in HeaderTank:resources {
            if not res:name = "ElectricCharge" set res:enabled to bool.
            else set res:enabled to true.
        }
    }
}


function SetShipBGPage {
    if ShipType = "Cargo" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_cargo".
    }
    if ShipType = "Block1" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1".
    }
    if ShipType = "Block1Cargo" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1cargo".
    }
    if ShipType = "Block1CargoExp" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1cargoexp".
    }
    if ShipType = "Block1Exp" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1exp".
    }
    if ShipType = "Block1PEZ" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1PEZ".
    }
    if ShipType = "Block1PEZExp" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block1PEZexp".
    }
    if ShipType = "Block2PEZ" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block2PEZ".
    }
    if ShipType = "Block2Cargo" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block2Cargo".
    }
    if ShipType = "Block3PEZ" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block3PEZ".
    }
    if ShipType = "Block3Cargo" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_block3Cargo".
    }
    if ShipType = "Crew" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_crew".
    }
    if ShipType = "Tanker" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_tanker".
    }
    if ShipType = "Expendable" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_expendable".
    }
    if ShipType = "Depot" {
        set textbox:style:bg to "starship_img/starship_main_square_bg_depot".
    }
}


function GetShipRotation {
    if not (TargetOLM = "false") {
        //print vang(TowerHeadingVector, heading(90,0):vector).

        set shipPos to Nose:position - facing:forevector * min(ShipHeight,RadarAlt).

        if PadB {
            if Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded set TowerHeadingVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position - Vessel(TargetOLM):PARTSNAMED("OLIT.2")[0]:position)*angleAxis(-3.8,up:vector).
            if Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded and vAng(shipPos-Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position,TowerHeadingVector) < 80 {
                set varVec to vxcl(up:vector, shipPos - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position + vxcl(TowerHeadingVector,GSVec)) * min(1,RadarRatio).
                if defined myFuturePos set varVec to vxcl(up:vector, vxcl(TowerHeadingVector,myFuturePos)*0.5 * min(1,RadarRatio) - Vessel(TargetOLM):PARTSNAMED("PadB.Chopsticks")[0]:position + shipPos).
                set varR to vang(varVec, TowerHeadingVector).
                if vAng(vCrs(TowerHeadingVector,up:vector),varVec) < 90 set varR to -varR.
            }
            else set varR to 8.
        }
        else {
            if Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded set TowerHeadingVector to vxcl(up:vector, Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position - Vessel(TargetOLM):PARTSTITLED("Starship Orbital Launch Integration Tower Base")[0]:position).
            if Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded and vAng(shipPos-Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position,TowerHeadingVector) < 80 {
                set varVec to vxcl(up:vector, shipPos - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position + vxcl(TowerHeadingVector,GSVec)) * min(1,RadarRatio).
                if defined myFuturePos set varVec to vxcl(up:vector, vxcl(TowerHeadingVector,myFuturePos)*0.5 * min(1,RadarRatio) - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position + shipPos).
                set varR to vang(varVec, TowerHeadingVector).
                if vAng(vCrs(TowerHeadingVector,up:vector),varVec) < 90 set varR to -varR.
            }
            else set varR to 8.
        }


        //set THVd to vecdraw(v(0, 0, 0), TowerHeadingVector, blue, "Tower Heading", 20, true, 0.005, true, true).
        //set THVc to vecdraw(v(0, 0, 0), AngleAxis(-30, up:vector) * TowerHeadingVector, red, "Tower Arms Measuring", 20, true, 0.005, true, true).
        //set ShpAng to vecdraw(v(0, 0, 0), vxcl(up:vector, shipPos - Vessel(TargetOLM):PARTSNAMED("SLE.SS.OLIT.MZ")[0]:position), yellow, "Ship Angle", 20, true, 0.005, true, true).

        return min(max(varR, -64), 48).
    }
}


function updateTelemetry {

    if ShipSubType:contains("Block2") or ShipType:contains("Block2") or ShipType:contains("Block3") {
        if Boosterconnected {
            if vAng(Tank:facing:forevector, vxcl(up:vector, velocity:surface)) < 90 set currentPitch to vAng(Tank:facing:forevector,up:vector).
            else set currentPitch to 360-vAng(Tank:facing:forevector,up:vector).
            if round(currentPitch) = 360 set currentPitch to 0.
            set sAttitude:style:bg to "starship_img/ShipStackAttitude/Block2/"+round(abs(currentPitch)):tostring.
        }
        else {
            if not LandingBurnStarted {
                if vAng(Tank:facing:forevector, vxcl(up:vector, velocity:surface)) < 90 set currentPitch to 360-vang(Tank:facing:forevector,up:vector).
                else set currentPitch to vang(Tank:facing:forevector,up:vector).
                if round(currentPitch) = 360 set currentPitch to 0.
            }
            else {
                if vAng(Tank:facing:forevector, LandingBurnDirection) < 90 set currentPitch to 360-vang(Tank:facing:forevector,up:vector).
                else set currentPitch to vang(Tank:facing:forevector,up:vector).
                if round(currentPitch) = 360 set currentPitch to 0.
            }
            set sAttitude:style:bg to "starship_img/ShipAttitude/Block2/"+round(abs(currentPitch)):tostring.
        }
    } 
    else {
        if Boosterconnected {
            if vAng(Tank:facing:forevector, vxcl(up:vector, velocity:surface)) < 90 set currentPitch to vAng(Tank:facing:forevector,up:vector).
            else set currentPitch to 360-vAng(Tank:facing:forevector,up:vector).
            if round(currentPitch) = 360 set currentPitch to 0.
            set sAttitude:style:bg to "starship_img/ShipStackAttitude/"+round(abs(currentPitch)):tostring.
        }
        else {
            if not LandingBurnStarted {
                if vAng(Tank:facing:forevector, vxcl(up:vector, velocity:surface)) < 90 set currentPitch to 360-vang(Tank:facing:forevector,up:vector).
                else set currentPitch to vang(Tank:facing:forevector,up:vector).
                if round(currentPitch) = 360 set currentPitch to 0.
            }
            else {
                if vAng(Tank:facing:forevector, LandingBurnDirection) < 90 set currentPitch to 360-vang(Tank:facing:forevector,up:vector).
                else set currentPitch to vang(Tank:facing:forevector,up:vector).
                if round(currentPitch) = 360 set currentPitch to 0.
            }
            set sAttitude:style:bg to "starship_img/ShipAttitude/"+round(abs(currentPitch)):tostring.
        }
    }


    set shipAltitude to RadarAlt.
    set shipSpeed to ship:airspeed.
    
    set ch4 to 0.
    set mch4 to 0.
    set lox to 0.
    set mlox to 0.


    if defined HeaderTank {
        for res in HeaderTank:resources {
            if res:name = "LiquidFuel" {
                set ch4 to res:amount.
                set mch4 to res:capacity.
            }
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set ch4 to res:amount.
                set mch4 to res:capacity.
            }
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set lox to res:amount.
                set mlox to res:capacity.
            }
        }
    }
    for res in Tank:resources {
        if res:name = "LiquidFuel" {
            set ch4 to ch4 + res:amount.
            set mch4 to mch4 + res:capacity.
        }
        if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
            set ch4 to ch4 + res:amount.
            set mch4 to mch4 + res:capacity.
        }
        if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
            set lox to lox + res:amount.
            set mlox to mlox + res:capacity.
        }
    }
    if FNBship {
        for res in sCMNTank:resources {
            if res:name = "LiquidFuel" {
                set ch4 to ch4 + res:amount.
                set mch4 to mch4 + res:capacity.
            }
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set ch4 to ch4 + res:amount.
                set mch4 to mch4 + res:capacity.
            }
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set lox to lox + res:amount.
                set mlox to mlox + res:capacity.
            }
        }
        for res in sCH4Tank:resources {
            if res:name = "LiquidFuel" {
                set ch4 to ch4 + res:amount.
                set mch4 to mch4 + res:capacity.
            }
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set ch4 to ch4 + res:amount.
                set mch4 to mch4 + res:capacity.
            }
        }
    }

    set shipLOX to lox*100/mlox.
    set shipCH4 to ch4*100/max(0.1,mch4).

    set engCount to 0.
    set SLactive to 0.
    set engCountVar to 1.
    for eng in SLEngines {
        if eng:hassuffix("activate")
            if eng:thrust > 10 {
                set engCount to engCount + engCountVar.
                set SLactive to SLactive + 1.
            }
        set engCountVar to engCountVar*2.
    }
    for eng in VACEngines {
        if eng:hassuffix("activate")
            if eng:thrust > 10 set engCount to engCount + engCountVar.
        set engCountVar to engCountVar*2.
    }
    set picPath to "starship_img/EngPic" + VACEngines:length + "Vac/" + engCount:tostring.
    if  ShipType:contains("SN") set picPath to "starship_img/EngPic0Vac/" + engCount:tostring.
    set sEngines:style:bg to picPath.
    if SLEngines[0]:hassuffix("activate") if SLEngines[0]:thrust < 60 set SL0Off to true.
    else set SL0Off to false. else set SL0Off to false.

    
    if shipSpeed < 9999 set sSpeed:text to "<b><size=24>SPEED</size>          </b> " + round(shipSpeed*3.6) + " <size=24>KM/H</size>".
    else set sSpeed:text to "<b><size=24>SPEED</size>       </b> " + round(shipSpeed*3.6) + " <size=24>KM/H</size>".
    if shipAltitude > 99999 {
        set sAltitude:text to "<b><size=24>ALTITUDE</size>       </b> " + round(shipAltitude/1000) + " <size=24>KM</size>".
    } else if shipAltitude > 999 {
        set sAltitude:text to "<b><size=24>ALTITUDE</size>       </b> " + round(shipAltitude/1000,1) + " <size=24>KM</size>".
    } else {
        set sAltitude:text to "<b><size=24>ALTITUDE</size>      </b> " + round(shipAltitude) + " <size=24>M</size>".
    }

    set sLOXLabel:text to "<b>LOX</b>   ".// + round(shipLOX,1) + " %".
    set sLOXSlider:style:overflow:right to -196*TScale + 2*round(shipLOX,1)*TScale.
    set sLOXNumber:text to round(shipLOX,1) + "%".

    if methane {
        set sCH4Label:text to "<b>CH4</b>   ".// + round(shipCH4,1) + " %".
        set sCH4Slider:style:overflow:right to -196*TScale + 2*round(shipCH4,1)*TScale.
        set sCH4Number:text to round(shipCH4,1) + "%".
    } else {
        set sCH4Label:text to "<b><color=red>Fuel</color></b>   ".// + round(shipCH4,1) + " %".
        set sCH4Slider:style:overflow:right to -196*TScale + 2*round(shipCH4,1)*TScale.
        set sCH4Number:text to round(shipCH4,1) + "%".
    }

    set shipThrust to 0.
    set ActiveSL to 0.
    for eng in SLEngines {
        if eng:hassuffix("activate") set shipThrust to shipThrust + eng:thrust.
        if eng:hassuffix("activate") if eng:thrust > 10 set ActiveSL to ActiveSL + 1.
    }
    if not SHipType:contains("SN") for eng in VACEngines {
        if eng:hassuffix("activate") set shipThrust to shipThrust + eng:thrust.
    }

    if Boosterconnected set currentThr to 0.
    else set currentThr to throttle.

    set sThrust:text to "<b>Thrust: </b> " + round(shipThrust) + " kN" + "          Throttle: " + min(round(currentThr,2)*100,100) + "%".

    set missionTimerNow to time:seconds-missionTimer.
    if missionTimerNow < 0 {
        set missionTimerNow to -missionTimerNow.
        set TMinus to true.
    } 
    else set TMinus to false.

    set hoursV to missionTimerNow/60/60.
    set Thours to round(hoursV).
    if hoursV < Thours {
        set Thours to Thours - 1.
    }

    set minV to missionTimerNow/60 - Thours*60.
    set Tminutes to round(minV).
    if minV < Tminutes {
        set Tminutes to Tminutes - 1.
    }
    
    set Tseconds to missionTimerNow - Thours*60*60 - Tminutes*60.
    set Tseconds to round(Tseconds).
    if Tseconds = 60 set Tseconds to 59.

    if Thours < 9.1 {
        set Thours to "0"+Thours.
    }
    if Tminutes < 9.1 {
        set Tminutes to "0"+Tminutes.
    }
    if Tseconds < 9.1 {
        set Tseconds to "0"+Tseconds.
    }
    if Boosterconnected or runningprogram = "LAUNCH" or runningprogram:contains("Insertion") {
        set missionTimeLabel:text to "".
        set ClockHeader:text to "".
        VersionDisplay:hide().
    } else if TMinus {
        set missionTimeLabel:text to "T- "+Thours+":"+Tminutes+":"+Tseconds.
        set ClockHeader:text to MissionName.
        VersionDisplay:show().
    } else {
        set missionTimeLabel:text to "T+ "+Thours+":"+Tminutes+":"+Tseconds.
        set ClockHeader:text to MissionName.
        VersionDisplay:show().
    }
    
}

