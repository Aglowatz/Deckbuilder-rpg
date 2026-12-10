extends GutTest
## Dec 9: the Verdant Dump's animated animals (the roaming boar, goat and raccoon, the stable animals, the small critters) never go
## see-through. The boar is about 2 m across, right on the occlusion fader's line between a small prop and a tall occluder, and its
## animation moved it across that line: the fade probe failed on some runs. `HeapModels.pet` names the type once, for every animal.


func _meshes(node: Node, found: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		found.append(node as MeshInstance3D)
	for child: Node in node.get_children():
		_meshes(child, found)


func test_every_pet_names_its_fade_type_within_the_faders_reach() -> void:
	for model: String in ["animal-hog", "animal-deer", "animal-cat", "animal-fox", "animal-bunny", "animal-chick"]:
		var pet: Node3D = HeapModels.pet(model)
		assert_eq(str(pet.get_meta(&"fade_type", "")), "small_prop", model)
		var meshes: Array[MeshInstance3D] = []
		_meshes(pet, meshes)
		assert_gt(meshes.size(), 0, "%s has meshes" % model)
		for mesh: MeshInstance3D in meshes:
			# the fader looks at a mesh and three parents up (`OcclusionFader._explicit_type`)
			var node: Node = mesh
			var named: bool = false
			for _level: int in range(4):
				if node == null:
					break
				if node.has_meta(&"fade_type"):
					named = true
					break
				node = node.get_parent()
			assert_true(named, "%s / %s is within reach of the type" % [model, mesh.name])
		pet.free()


func test_a_named_small_prop_stays_one_at_the_boars_size() -> void:
	assert_eq(OcclusionFader.type_of(Vector3(2.1, 1.8, 1.9)), OcclusionFader.TALL_OCCLUDER, "by size alone the boar is a tall occluder...")
	assert_eq(OcclusionFader.type_of(Vector3(1.9, 1.6, 1.8)), OcclusionFader.SMALL_PROP, "...or a small prop, a step of its animation later")
	assert_eq(OcclusionFader.type_of(Vector3(2.1, 1.8, 1.9), "root", OcclusionFader.SMALL_PROP), OcclusionFader.SMALL_PROP, "named: always a small prop")
	assert_eq(OcclusionFader.type_of(Vector3(1.9, 1.6, 1.8), "root", OcclusionFader.SMALL_PROP), OcclusionFader.SMALL_PROP)
