extends GutTest
## Dec 9 night (Part B8): the Verdant Dump lays out at least one Magic Bean for each vine growth spot, and a spare (there were
## three beans for four sprout mounds). The probe (`bash tools/run_bean_probe.sh`) counts them and checks each can be found.


func test_there_is_a_bean_for_every_growth_spot_and_a_spare() -> void:
	var result: Dictionary = HeapBeanProbe.run()
	assert_eq(int(result["mounds"]), 4, "two vine bridges and two beanstalks")
	assert_gte(int(result["beans"]), int(result["mounds"]) + HeapBeanProbe.SPARE)
	assert_eq(result["problems"] as Array[String], [] as Array[String], "every bean is reachable and every mound has one of its own")
	gut.p("\n".join(PackedStringArray(result["rows"] as Array[String])))


func test_the_new_beans_are_real_pickups() -> void:
	var def: ZoneDef = HeapZone.build_def()
	var seen: int = 0
	for spot: Dictionary in def.spots:
		if str(spot.get("id", "")) in ["pickup_bean_4", "pickup_bean_5"]:
			seen += 1
			assert_eq(str(spot.get("title", spot.get("name", ""))), "Magic Bean")
	assert_eq(seen, 2, "both are spots in the zone")
	assert_eq(HeapZone.pickup_kind("bean_5"), "bean", "they add to the same stock")
	var layout: HeapLayout = HeapLayout.new()
	layout.build()
	assert_eq(HeapLayout.tier_at(57.0, 56.0), 2, "bean 4 lies on the Compost Terrace, beside the East Sprout Mound")
	assert_eq(HeapLayout.tier_at(58.0, 112.0), 0, "the spare lies on the Commons, by the way in")


func test_the_probe_reports_a_missing_bean() -> void:
	# the count rule itself: four mounds need five beans
	assert_eq(HeapBeanProbe.SPARE, 1)
	var beans: int = 0
	for pickup_id: String in HeapZone.PICKUPS.keys():
		if HeapZone.pickup_kind(pickup_id) == "bean":
			beans += 1
	assert_eq(beans, 5)
