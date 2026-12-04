#include "script_component.hpp"
/*
 * Author: YonV
 * Bursts the shell at the fuze point (its own HE and ACE frag hit infantry and
 * vehicles) and adds distance-scaled damage to UAVs within the lethal radius.
 * Routes UAV damage via remoteExec for non-local targets.
 * Generalized from the anti-drone module's fnc_detonateAD.sqf.
 *
 * Arguments:
 * 0: Projectile <OBJECT>
 * 1: Lethal radius in metres <NUMBER>
 * 2: Maximum damage at point blank (1.0 = guaranteed kill) <NUMBER>
 * 3: Burst position ASL (optional, default: the projectile's own position) <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_proj",     objNull, [objNull]],
    ["_lethal",   7,       [0]],
    ["_dmg",      0.6,     [0]],
    ["_burstPos", [],      [[]]]
];

// The fuze bursts at the closest point of approach the tracker found, not at
// wherever the round has flown on to. At 1050+ m/s those are up to ~18 m apart
// - far enough that the falloff below would otherwise return zero damage.
if (count _burstPos < 3) then { _burstPos = getPosASL _proj; };
private _bpos = ASLToAGL _burstPos;

// Burst the real shell at the fuze point so its own HE (indirectHit) and ACE
// frag do the damage. Deleting it instead (the old behaviour) threw the warhead
// away: vehicles took nothing, and the scripted setDamage below is ignored by
// ACE medical, so infantry took nothing either.
_proj setPosASL _burstPos;
triggerAmmo _proj;

// Extra scripted kill chance on drones only (counter-UAS tuning settings).
{
    private _f = 1 - ((_burstPos distance (getPosASL _x)) / _lethal);
    if (_f > 0) then {
        private _newDmg = (damage _x) + (_f * _dmg);
        if (local _x) then {
            _x setDamage _newDmg;
        } else {
            [_x, _newDmg] remoteExec ["setDamage", _x];
        };
    };
} forEach ((_bpos nearEntities [["Air", "UAV"], _lethal]) select { unitIsUAV _x });
