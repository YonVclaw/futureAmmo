#include "script_component.hpp"
/*
 * Author: YonV
 * Mk383 EMP-M screen effect on the local player; called via remoteExec from fnc_emp.
 *
 * Arguments:
 * 0: Effect duration in seconds <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */
params [["_dur", 8, [0]]];

if (!hasInterface) exitWith {};

"dynamicBlur" ppEffectEnable true;
"dynamicBlur" ppEffectAdjust [6]; "dynamicBlur" ppEffectCommit 0.1;
[{ "dynamicBlur" ppEffectAdjust [0]; "dynamicBlur" ppEffectCommit 1.5 }, [], _dur] call CBA_fnc_waitAndExecute;
hint parseText "<t color='#ffcc00'>** EMP — systems disrupted **</t>";
