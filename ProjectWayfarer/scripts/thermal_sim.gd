extends Node
class_name ThermalSim
signal updated
const AMBIENT_C := 22.0
const RESET_C := 75.0
var electrical: ElectricalSim
var temperature_c := 40.0
var heat_source_enabled := true
var automatic_protection := true
var thermal_trip := false
var alarm_acknowledged := false
var heat_input_kw := 0.0
var heat_removed_kw := 0.0
func _physics_process(dt: float) -> void:
    if electrical == null or dt <= 0.0: return
    heat_input_kw = (18.0 + electrical.generator_output_kw * 0.8) if heat_source_enabled and electrical.generator_running else 0.0
    var cooling := (electrical.primary.efficiency() if electrical.primary.running else 0.0) + (electrical.backup.efficiency() if electrical.backup.running else 0.0)
    heat_removed_kw = maxf(0.0, temperature_c - AMBIENT_C) * (0.055 + 0.85 * cooling)
    temperature_c = maxf(AMBIENT_C, temperature_c + (heat_input_kw - heat_removed_kw) * dt / 180.0)
    if automatic_protection and temperature_c >= 110.0 and not thermal_trip:
        thermal_trip = true
        electrical.generator_running = false
        alarm_acknowledged = false
    updated.emit()
func command(action: String) -> void:
    match action:
        "heater": heat_source_enabled = not heat_source_enabled
        "auto": automatic_protection = not automatic_protection
        "ack": alarm_acknowledged = true
        "reset":
            if temperature_c <= RESET_C: thermal_trip = false
func alarm_text() -> String:
    if thermal_trip: return "CRITICAL: THERMAL TRIP"
    if temperature_c >= 110.0: return "CRITICAL: OVERHEAT"
    if temperature_c >= 85.0: return "WARNING: HIGH TEMPERATURE"
    return "NORMAL"
