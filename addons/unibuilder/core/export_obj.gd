@tool
class_name UBExportObj
extends RefCounted
## Serializes a UBMeshData to Wavefront OBJ text. Shared positions become `v`
## lines; each face emits its per-corner UVs (`vt`, V flipped to OBJ's
## bottom-left origin), its per-corner normals (`vn`, smoothed by smoothing
## group exactly as the compiler shades them), and an n-gon `f` line. Corner
## order is reversed because OBJ fronts wind CCW while UBFace fronts wind CW.
## Material slots map to `usemtl`, smoothing groups to `s`.
##
## UV selection matches the compiler: manual per-corner coords when they are
## parallel to the loop, else the auto projection. Pass the node's global
## transform so world-anchored faces export the UVs they display.


static func to_obj(data, object_name := "unibuilder", mtllib := "",
		world_transform := Transform3D.IDENTITY) -> String:
	var out := PackedStringArray()
	out.append("# Exported by Unibuilder")
	if not mtllib.is_empty():
		out.append("mtllib " + mtllib)
	out.append("o " + object_name)
	for p in data.positions:
		out.append("v %.6f %.6f %.6f" % [p.x, p.y, p.z])
	var vt := PackedStringArray()
	var vn := PackedStringArray()
	var body := PackedStringArray()
	var vt_count := 0
	var vn_count := 0
	var current_material := -1
	var current_smoothing := -1
	var vn_index := {}
	var topo := UBTopology.build(data)
	var face_normals := PackedVector3Array()
	face_normals.resize(data.faces.size())
	for fi in data.faces.size():
		face_normals[fi] = data.face_normal(data.faces[fi])
	for fi in data.faces.size():
		var face = data.faces[fi]
		if face.vertices.size() < 3:
			continue
		var corners := PackedVector3Array()
		for vi in face.vertices:
			corners.append(data.positions[vi])
		var normal: Vector3 = face_normals[fi]

		var corner_vn := PackedInt32Array()
		for vi in face.vertices:
			var cn := UBMeshCompiler.corner_normal(data, topo, face_normals, fi, vi)
			var line := "vn %.6f %.6f %.6f" % [cn.x, cn.y, cn.z]
			if not vn_index.has(line):
				vn.append(line)
				vn_count += 1
				vn_index[line] = vn_count
			corner_vn.append(vn_index[line])
		var uvs: PackedVector2Array = (
			face.uv_coords
			if face.uv_manual and face.uv_coords.size() == face.vertices.size()
			else UBUVUnwrap.face_uvs(corners, normal, face, world_transform))
		for uv in uvs:
			vt.append("vt %.6f %.6f" % [uv.x, 1.0 - uv.y])
		if face.material_index != current_material:
			current_material = face.material_index
			body.append("usemtl " + _material_name(data, current_material))
		if face.smoothing_group != current_smoothing:
			current_smoothing = face.smoothing_group
			body.append("s off" if current_smoothing == 0 else "s %d" % current_smoothing)
		var refs := PackedStringArray()
		for i in range(face.vertices.size() - 1, -1, -1):
			refs.append("%d/%d/%d" % [face.vertices[i] + 1, vt_count + i + 1, corner_vn[i]])
		body.append("f " + " ".join(refs))
		vt_count += face.vertices.size()
	out.append_array(vt)
	out.append_array(vn)
	out.append_array(body)
	return "\n".join(out) + "\n"


## MTL sidecar: one newmtl per slot any face references, with diffuse color (Kd)
## from a StandardMaterial3D's albedo_color and map_Kd naming the albedo
## texture's file name. The texture itself is not copied. Non-standard
## materials export as plain white.
static func to_mtl(data) -> String:
	var used := {}
	for f in data.faces:
		used[f.material_index] = true
	var slots: Array = used.keys()
	slots.sort()
	var out := PackedStringArray()
	out.append("# Exported by Unibuilder")
	for slot in slots:
		out.append("newmtl " + _material_name(data, slot))
		var std: StandardMaterial3D = null
		if slot >= 0 and slot < data.material_slots.size():
			std = data.material_slots[slot] as StandardMaterial3D
		var kd: Color = std.albedo_color if std != null else Color.WHITE
		out.append("Kd %.6f %.6f %.6f" % [kd.r, kd.g, kd.b])
		if std != null and std.albedo_texture != null:
			var tex_path: String = std.albedo_texture.resource_path
			if not tex_path.is_empty():
				out.append("map_Kd " + tex_path.get_file())
	return "\n".join(out) + "\n"


static func _material_name(data, slot: int) -> String:
	var base := _base_material_name(data, slot)
	for prior in slot:
		if _base_material_name(data, prior) == base:
			return "%s_%d" % [base, slot]
	return base


static func _base_material_name(data, slot: int) -> String:
	if slot >= 0 and slot < data.material_slots.size() and data.material_slots[slot] != null:
		var m: Material = data.material_slots[slot]
		if not m.resource_name.is_empty():
			return m.resource_name.validate_filename().replace(" ", "_")
	return "mat_%d" % slot
