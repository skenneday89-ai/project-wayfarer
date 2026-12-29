extends ShipEquipment
class_name CoolantPump
var requested := false
var breaker_closed := true
var running := false
var rated_load_kw := 35.0
func can_run() -> bool:
    return requested and breaker_closed and not faulted and not isolated and health > 0.05
