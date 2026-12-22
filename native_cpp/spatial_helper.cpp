// Optional GDExtension stub (godot-cpp, Godot 4.2+). Not required by the game.
// Fast distance / nearest-point / segment-vs-rect checks for future use.
// Build with the godot-cpp SCons template, then rename
// spatial_helper.gdextension.example -> spatial_helper.gdextension.

#include <algorithm>
#include <cmath>

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/defs.hpp>
#include <godot_cpp/godot.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/rect2.hpp>
#include <godot_cpp/variant/vector2.hpp>

using namespace godot;

class SpatialHelper : public RefCounted {
	GDCLASS(SpatialHelper, RefCounted)

protected:
	static void _bind_methods() {
		ClassDB::bind_method(D_METHOD("distances_squared", "points", "origin"), &SpatialHelper::distances_squared);
		ClassDB::bind_method(D_METHOD("nearest_index", "points", "origin", "max_distance"), &SpatialHelper::nearest_index);
		ClassDB::bind_method(D_METHOD("segment_hits_rects", "a", "b", "rects"), &SpatialHelper::segment_hits_rects);
	}

public:
	PackedFloat32Array distances_squared(const PackedVector2Array &p_points, const Vector2 &p_origin) const {
		PackedFloat32Array out;
		out.resize(p_points.size());
		for (int64_t i = 0; i < p_points.size(); i++) {
			Vector2 d = p_points[i] - p_origin;
			out[i] = d.x * d.x + d.y * d.y;
		}
		return out;
	}

	int64_t nearest_index(const PackedVector2Array &p_points, const Vector2 &p_origin, double p_max_distance) const {
		int64_t best = -1;
		double best_d = p_max_distance * p_max_distance;
		for (int64_t i = 0; i < p_points.size(); i++) {
			Vector2 d = p_points[i] - p_origin;
			double dd = (double)d.x * d.x + (double)d.y * d.y;
			if (dd < best_d) {
				best_d = dd;
				best = i;
			}
		}
		return best;
	}

	bool segment_hits_rects(const Vector2 &p_a, const Vector2 &p_b, const Array &p_rects) const {
		for (int64_t i = 0; i < p_rects.size(); i++) {
			Rect2 r = p_rects[i];
			if (_segment_hits_rect(p_a, p_b, r)) {
				return true;
			}
		}
		return false;
	}

private:
	static bool _segment_hits_rect(const Vector2 &a, const Vector2 &b, const Rect2 &r) {
		double t0 = 0.0, t1 = 1.0;
		const double d[2] = { (double)b.x - a.x, (double)b.y - a.y };
		const double o[2] = { a.x, a.y };
		const double lo[2] = { r.position.x, r.position.y };
		const double hi[2] = { (double)r.position.x + r.size.x, (double)r.position.y + r.size.y };
		for (int axis = 0; axis < 2; axis++) {
			if (std::fabs(d[axis]) < 1e-9) {
				if (o[axis] < lo[axis] || o[axis] > hi[axis]) {
					return false;
				}
			} else {
				double inv = 1.0 / d[axis];
				double ta = (lo[axis] - o[axis]) * inv;
				double tb = (hi[axis] - o[axis]) * inv;
				if (ta > tb) {
					std::swap(ta, tb);
				}
				t0 = std::max(t0, ta);
				t1 = std::min(t1, tb);
				if (t0 > t1) {
					return false;
				}
			}
		}
		return true;
	}
};

void initialize_spatial_helper_module(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}
	GDREGISTER_CLASS(SpatialHelper);
}

void uninitialize_spatial_helper_module(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}
}

extern "C" {
GDExtensionBool GDE_EXPORT spatial_helper_init(
		GDExtensionInterfaceGetProcAddress p_get_proc_address,
		const GDExtensionClassLibraryPtr p_library,
		GDExtensionInitialization *r_initialization) {
	GDExtensionBinding::InitObject init_obj(p_get_proc_address, p_library, r_initialization);
	init_obj.register_initializer(initialize_spatial_helper_module);
	init_obj.register_terminator(uninitialize_spatial_helper_module);
	init_obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
	return init_obj.init();
}
}
