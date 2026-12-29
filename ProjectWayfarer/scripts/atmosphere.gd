extends Node
class_name AtmosphereSim
signal updated
var electrical: ElectricalSim
var rooms: Dictionary = {
    "engineering": {"o2": 21.0, "co2": 0.04, "inert": 80.26, "leak": false},
    "airlock": {"o2": 21.0, "co2": 0.04, "inert": 80.26, "leak": false}
}
var door_open := false
var isolation_valve_open := true
var oxygen_reserve := 400.0
var nitrogen_reserve := 900.0
var life_support_enabled := true
var occupant_room := "engineering"
func pressure(key: String) -> float:
    var r: Dictionary = rooms[key]
    return float(r["o2"]) + float(r["co2"]) + float(r["inert"])
func oxygen_fraction(key: String) -> float:
    return float(rooms[key]["o2"]) / maxf(pressure(key), 0.01)
func _physics_process(dt: float) -> void:
    if dt <= 0.0 or electrical == null: return
    for key in rooms.keys():
        var r: Dictionary = rooms[key]
        if bool(r["leak"]):
            var fraction := clampf(0.035 * dt, 0.0, 0.9)
            for gas in ["o2", "co2", "inert"]:
                r[gas] = maxf(0.0, float(r[gas]) * (1.0 - fraction))
    if door_open:
        var a: Dictionary = rooms["engineering"]
        var b: Dictionary = rooms["airlock"]
        for gas in ["o2", "co2", "inert"]:
            var flow := (float(a[gas]) - float(b[gas])) * clampf(0.25 * dt, 0.0, 0.45)
            a[gas] = maxf(0.0, float(a[gas]) - flow)
            b[gas] = maxf(0.0, float(b[gas]) + flow)
    var occupied: Dictionary = rooms[occupant_room]
    var breath := minf(float(occupied["o2"]), 0.002 * dt)
    occupied["o2"] = float(occupied["o2"]) - breath
    occupied["co2"] = float(occupied["co2"]) + breath
    if life_support_enabled and electrical.life_support_running:
        for key in rooms.keys():
            if key == "airlock" and not isolation_valve_open: continue
            var r: Dictionary = rooms[key]
            r["co2"] = maxf(0.0, float(r["co2"]) - 0.055 * dt)
            var add_o2 := minf(minf(maxf(0.0, 21.0 - float(r["o2"])), 0.38 * dt), oxygen_reserve)
            r["o2"] = float(r["o2"]) + add_o2
            oxygen_reserve -= add_o2
            var add_inert := minf(minf(maxf(0.0, 80.26 - float(r["inert"])), 0.9 * dt), nitrogen_reserve)
            r["inert"] = float(r["inert"]) + add_inert
            nitrogen_reserve -= add_inert
    updated.emit()
func hazard(key: String) -> String:
    if pressure(key) < 60.0: return "CRITICAL: LOW PRESSURE"
    if float(rooms[key]["o2"]) < 16.0: return "WARNING: LOW O2"
    if float(rooms[key]["co2"]) > 1.0: return "WARNING: HIGH CO2"
    return "NORMAL"
func command(action: String) -> void:
    match action:
        "door": door_open = not door_open
        "airlock_leak": rooms["airlock"]["leak"] = not bool(rooms["airlock"]["leak"])
        "engineering_leak": rooms["engineering"]["leak"] = not bool(rooms["engineering"]["leak"])
        "airlock_valve": isolation_valve_open = not isolation_valve_open
        "atmo_auto": life_support_enabled = not life_support_enabled
    updated.emit()
func save_data() -> Dictionary:
    return {"rooms": rooms.duplicate(true), "door_open": door_open, "isolation_valve_open": isolation_valve_open, "oxygen_reserve": oxygen_reserve, "nitrogen_reserve": nitrogen_reserve, "life_support_enabled": life_support_enabled}
func load_data(d: Dictionary) -> void:
    var saved_rooms: Dictionary = d.get("rooms", {})
    for key in rooms.keys():
        if not saved_rooms.has(key): continue
        var saved: Dictionary = saved_rooms[key]
        for gas in ["o2", "co2", "inert"]:
            rooms[key][gas] = clampf(float(saved.get(gas, rooms[key][gas])), 0.0, 200.0)
        rooms[key]["leak"] = bool(saved.get("leak", false))
    door_open = bool(d.get("door_open", false))
    isolation_valve_open = bool(d.get("isolation_valve_open", true))
    oxygen_reserve = clampf(float(d.get("oxygen_reserve", 400.0)), 0.0, 400.0)
    nitrogen_reserve = clampf(float(d.get("nitrogen_reserve", 900.0)), 0.0, 900.0)
    life_support_enabled = bool(d.get("life_support_enabled", true))
    updated.emit()
