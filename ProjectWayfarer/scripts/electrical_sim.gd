extends Node
class_name ElectricalSim
signal updated
const EquipmentScript = preload("res://scripts/equipment.gd")
const PumpScript = preload("res://scripts/pump.gd")
const GENERATOR_MAX_KW := 120.0
const BATTERY_CAPACITY_KWH := 20.0
const BATTERY_MAX_KW := 60.0
const BATTERY_EFFICIENCY := 0.92
const AUX_LOAD_KW := 15.0
const LIFE_SUPPORT_LOAD_KW := 8.0
var generator: ShipEquipment
var primary: CoolantPump
var backup: CoolantPump
var generator_running := true
var generator_setpoint_kw := 70.0
var generator_output_kw := 0.0
var battery_charge_kwh := 10.0
var battery_enabled := true
var backup_auto := true
var life_support_requested := true
var life_support_running := false
var bus_demand_kw := 0.0
var bus_supplied_kw := 0.0
var battery_power_kw := 0.0
var bus_energized := false
func _ready() -> void:
    generator = EquipmentScript.new()
    generator.equipment_id = "GEN-01"
    generator.wear_per_hour = 0.004
    add_child(generator)
    primary = PumpScript.new()
    primary.equipment_id = "PUMP-A"
    primary.requested = true
    add_child(primary)
    backup = PumpScript.new()
    backup.equipment_id = "PUMP-B"
    add_child(backup)
func _physics_process(dt: float) -> void:
    if dt <= 0.0: return
    generator.operate(dt, generator_running)
    generator_output_kw = clampf(generator_setpoint_kw * generator.efficiency(), 0.0, GENERATOR_MAX_KW) if generator_running else 0.0
    var available := generator_output_kw
    if battery_enabled and battery_charge_kwh > 0.0:
        available += minf(BATTERY_MAX_KW, battery_charge_kwh * 3600.0 * BATTERY_EFFICIENCY / dt)
    bus_energized = available >= AUX_LOAD_KW
    var remaining := maxf(0.0, available - (AUX_LOAD_KW if bus_energized else 0.0))
    life_support_running = bus_energized and life_support_requested and remaining >= LIFE_SUPPORT_LOAD_KW
    if life_support_running: remaining -= LIFE_SUPPORT_LOAD_KW
    if backup_auto:
        backup.requested = primary.faulted or primary.health < 0.6 or not primary.breaker_closed
    primary.running = bus_energized and primary.can_run() and remaining >= primary.rated_load_kw
    if primary.running: remaining -= primary.rated_load_kw
    backup.running = bus_energized and backup.can_run() and remaining >= backup.rated_load_kw and not (backup_auto and primary.running)
    primary.operate(dt, primary.running)
    backup.operate(dt, backup.running)
    bus_demand_kw = (AUX_LOAD_KW if bus_energized else 0.0) + (LIFE_SUPPORT_LOAD_KW if life_support_running else 0.0) + (primary.rated_load_kw if primary.running else 0.0) + (backup.rated_load_kw if backup.running else 0.0)
    var shortfall := maxf(0.0, bus_demand_kw - generator_output_kw)
    var surplus := maxf(0.0, generator_output_kw - bus_demand_kw)
    battery_power_kw = 0.0
    if battery_enabled:
        if shortfall > 0.0 and battery_charge_kwh > 0.0:
            battery_power_kw = minf(minf(shortfall, BATTERY_MAX_KW), battery_charge_kwh * 3600.0 * BATTERY_EFFICIENCY / dt)
            battery_charge_kwh = maxf(0.0, battery_charge_kwh - battery_power_kw * dt / (3600.0 * BATTERY_EFFICIENCY))
        elif surplus > 0.0 and battery_charge_kwh < BATTERY_CAPACITY_KWH:
            var charge_kw := minf(minf(surplus, BATTERY_MAX_KW), (BATTERY_CAPACITY_KWH - battery_charge_kwh) * 3600.0 / (dt * BATTERY_EFFICIENCY))
            battery_power_kw = -charge_kw
            battery_charge_kwh = minf(BATTERY_CAPACITY_KWH, battery_charge_kwh + charge_kw * dt * BATTERY_EFFICIENCY / 3600.0)
    bus_supplied_kw = minf(bus_demand_kw, generator_output_kw + maxf(0.0, battery_power_kw))
    updated.emit()
func command(action: String) -> void:
    match action:
        "generator":
            if not generator.faulted and not generator.isolated: generator_running = not generator_running
        "up": generator_setpoint_kw = minf(GENERATOR_MAX_KW, generator_setpoint_kw + 10.0)
        "down": generator_setpoint_kw = maxf(0.0, generator_setpoint_kw - 10.0)
        "breaker":
            primary.breaker_closed = not primary.breaker_closed
            if primary.breaker_closed: primary.isolated = false
        "pump": primary.requested = not primary.requested
        "battery": battery_enabled = not battery_enabled
        "backup_auto":
            backup_auto = not backup_auto
            if not backup_auto: backup.requested = false
        "backup_breaker":
            backup.breaker_closed = not backup.breaker_closed
            if backup.breaker_closed: backup.isolated = false
        "fault_a": primary.inject_fault()
        "fault_b": backup.inject_fault()
        "fault_gen":
            generator.inject_fault()
            generator_running = false
        "life_support": life_support_requested = not life_support_requested
