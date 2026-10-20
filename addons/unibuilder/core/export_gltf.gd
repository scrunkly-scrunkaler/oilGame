@tool
class_name UBExportGLTF
extends RefCounted
## glTF export: serializes the compiled mesh and materials through GLTFDocument.
## Binary .glb or text .gltf is chosen by the path's extension. Exports the
## render-ready mesh (triangulated, per-corner attributes), not the editable
## n-gon model, since glTF has no n-gons.


## Pass the node's global transform so world-anchored faces export the UVs
## they display, matching the OBJ exporter.
static func export_file(data, object_name: String, path: String,
		world_transform: Transform3D = Transform3D.IDENTITY) -> Error:
	var mi := MeshInstance3D.new()
	mi.name = object_name if not object_name.is_empty() else "unibuilder"
	mi.mesh = UBMeshCompiler.compile(data, world_transform)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(mi, state)
	if err == OK:
		err = doc.write_to_filesystem(state, path)
	mi.free()
	return err
