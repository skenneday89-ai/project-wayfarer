extends Node
class_name SurvivalSim
signal updated
var atmosphere: AtmosphereSim
var hunger := 100.0
var hydration := 100.0
var fatigue := 100.0
var hygiene := 100.0
var health := 100.0
var food_carried := 0
var water_carried := 0
var food_stock := 5
var water_stock := 5
var medical_stock := 3
var wash_water := 100.0
var rate_multiplier := 1.0
var status := "CREW SYSTEMS ONLINE"
func _physics_process(delta: float) -> void:
    if delta <= 0.0 or atmosphere == null: return
    var dt := minf(delta, 0.25)
    hunger = maxf(0.0, hunger - 0.065 * rate_multiplier * dt)
    hydration = maxf(0.0, hydration - 0.10 * rate_multiplier * dt)
    fatigue = maxf(0.0, fatigue - 0.075 * rate_multiplier * dt)
    hygiene = maxf(0.0, hygiene - 0.035 * rate_multiplier * dt)
    var room: String = atmosphere.occupant_room
    var o2 := float(atmosphere.rooms[room]["o2"])
    var co2 := float(atmosphere.rooms[room]["co2"])
    var pressure := atmosphere.pressure(room)
    var damage := 0.0
    if pressure < 60.0: damage += 0.65
    if o2 < 16.0: damage += 0.55
    if co2 > 1.0: damage += 0.35
    if hunger < 20.0: damage += 0.06
    if hydration < 20.0: damage += 0.12
    if fatigue < 15.0: damage += 0.04
    if hygiene < 10.0: damage += 0.02
    health = clampf(health - damage * dt, 0.0, 100.0)
    if pressure < 60.0 or o2 < 16.0 or co2 > 1.0:
        status = "ENVIRONMENTAL EXPOSURE: SEEK SAFE AIR"
    updated.emit()
func movement_multiplier() -> float:
    if health <= 5.0: return 0.30
    var factor := 1.0
    if fatigue < 20.0: factor *= 0.7
    if hydration < 20.0: factor *= 0.8
    if health < 35.0: factor *= 0.7
    return factor
func command(action: String) -> void:
    match action:
        "take_food":
            if food_stock > 0:
                food_stock -= 1
                food_carried += 1
                status = "FOOD PACK COLLECTED"
            else: status = "FOOD STORES EMPTY"
        "eat":
            if food_carried > 0:
                food_carried -= 1
                hunger = minf(100.0, hunger + 45.0)
                status = "MEAL CONSUMED"
            else: status = "NO FOOD IN INVENTORY"
        "take_water":
            if water_stock > 0:
                water_stock -= 1
                water_carried += 1
                status = "WATER BOTTLE COLLECTED"
            else: status = "WATER STORES EMPTY"
        "drink":
            if water_carried > 0:
                water_carried -= 1
                hydration = minf(100.0, hydration + 50.0)
                status = "WATER CONSUMED"
            else: status = "NO WATER IN INVENTORY"
        "sleep":
            fatigue = minf(100.0, fatigue + 35.0)
            status = "REST COMPLETED"
        "wash":
            if wash_water >= 5.0:
                wash_water -= 5.0
                hygiene = minf(100.0, hygiene + 50.0)
                status = "HYGIENE RESTORED"
            else: status = "INSUFFICIENT WASH WATER"
        "medical":
            if medical_stock > 0:
                medical_stock -= 1
                health = minf(100.0, health + 35.0)
                status = "TREATMENT ADMINISTERED"
            else: status = "NO MEDICAL SUPPLIES"
        "rate":
            if is_equal_approx(rate_multiplier, 1.0): rate_multiplier = 4.0
            elif is_equal_approx(rate_multiplier, 4.0): rate_multiplier = 0.25
            else: rate_multiplier = 1.0
            status = "SURVIVAL RATE x%.2f" % rate_multiplier
    updated.emit()
func save_data() -> Dictionary:
    return {"hunger": hunger, "hydration": hydration, "fatigue": fatigue, "hygiene": hygiene, "health": health, "food_carried": food_carried, "water_carried": water_carried, "food_stock": food_stock, "water_stock": water_stock, "medical_stock": medical_stock, "wash_water": wash_water, "rate_multiplier": rate_multiplier}
func load_data(d: Dictionary) -> void:
    for key in ["hunger", "hydration", "fatigue", "hygiene", "health"]:
        set(key, clampf(float(d.get(key, get(key))), 0.0, 100.0))
    for key in ["food_carried", "water_carried", "food_stock", "water_stock", "medical_stock"]:
        set(key, clampi(int(d.get(key, get(key))), 0, 100))
    wash_water = clampf(float(d.get("wash_water", wash_water)), 0.0, 100.0)
    var saved_rate := float(d.get("rate_multiplier", 1.0))
    rate_multiplier = saved_rate if saved_rate in [0.25, 1.0, 4.0] else 1.0
    status = "SURVIVAL STATE LOADED"
    updated.emit()
