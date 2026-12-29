extends Node
class_name MaintenanceSystem
signal changed
var electrical: ElectricalSim
var toolkit := false
var spares := 0
var stock_remaining := 3
var stage: Dictionary = {"generator": 0, "primary": 0, "backup": 0}
var status := "COLLECT TOOLS AND SPARES FROM STORES"
func command(action: String) -> void:
    match action:
        "toolkit":
            toolkit = true
            status = "TOOLKIT COLLECTED"
        "spare":
            if stock_remaining > 0:
                spares += 1
                stock_remaining -= 1
                status = "SPARE COLLECTED"
            else: status = "STORES EMPTY"
        "access_gen": interact("generator")
        "access_a": interact("primary")
        "access_b": interact("backup")
    changed.emit()
func interact(key: String) -> void:
    var e: ShipEquipment
    var safe := false
    match key:
        "generator":
            e = electrical.generator
            safe = not electrical.generator_running
        "primary":
            e = electrical.primary
            safe = not electrical.primary.breaker_closed and not electrical.primary.requested
        "backup":
            e = electrical.backup
            safe = not electrical.backup_auto and not electrical.backup.breaker_closed and not electrical.backup.requested
    if e == null: return
    var step: int = stage[key]
    if not safe: status = "ISOLATION REQUIRED: " + key
    elif step == 0:
        if not e.faulted: status = "NO FAULT: " + key
        elif not toolkit: status = "TOOLKIT REQUIRED"
        else:
            e.isolated = true
            stage[key] = 1
            status = "ACCESS OPEN: " + key
    elif step == 1:
        if not toolkit: status = "TOOLKIT REQUIRED"
        else:
            stage[key] = 2
            status = "FAILED MODULE REMOVED"
    elif step == 2:
        if spares < 1: status = "SPARE REQUIRED"
        else:
            spares -= 1
            stage[key] = 3
            status = "NEW MODULE INSTALLED"
    elif step == 3:
        if e.repair_if_isolated():
            e.isolated = false
            stage[key] = 0
            status = "COMMISSION COMPLETE: " + key
        else: status = "COMMISSION FAILED"
func stage_text(key: String) -> String:
    match int(stage.get(key, 0)):
        0: return "SEALED"
        1: return "OPEN"
        2: return "EMPTY"
        3: return "INSTALL READY"
    return "UNKNOWN"
