extends Node
class_name ShipEquipment
var equipment_id := ""
var health := 1.0
var faulted := false
var isolated := false
var wear_per_hour := 0.01
func operate(dt: float, active: bool) -> void:
    if active and not faulted and not isolated:
        health = maxf(0.0, health - wear_per_hour * dt / 3600.0)
        if health <= 0.05: faulted = true
func efficiency() -> float:
    return 0.0 if faulted or isolated else health
func inject_fault() -> void:
    faulted = true
    health = minf(health, 0.35)
func repair_if_isolated() -> bool:
    if not isolated: return false
    faulted = false
    health = 1.0
    return true
