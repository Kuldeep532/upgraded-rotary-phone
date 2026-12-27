@tool
extends EditorPlugin

var _android_export_plugin: AndroidExportPlugin


func _enter_tree() -> void:
	_android_export_plugin = AndroidExportPlugin.new()
	add_export_plugin(_android_export_plugin)


func _exit_tree() -> void:
	if _android_export_plugin != null:
		remove_export_plugin(_android_export_plugin)
		_android_export_plugin = null


class AndroidExportPlugin extends EditorExportPlugin:
	const PLUGIN_NAME := "KittenTTSAndroid"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		if debug:
			return PackedStringArray([
				PLUGIN_NAME + "/bin/debug/" + PLUGIN_NAME + "-debug.aar"
			])
		return PackedStringArray([
			PLUGIN_NAME + "/bin/release/" + PLUGIN_NAME + "-release.aar"
		])

	func _get_android_dependencies(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		return PackedStringArray([
			"com.microsoft.onnxruntime:onnxruntime-android:1.20.0"
		])

	func _get_android_manifest_activity_element_contents(platform: EditorExportPlatform, debug: bool) -> String:
		return """
		<intent-filter>
			<action android:name="android.intent.action.VIEW" />
			<category android:name="android.intent.category.DEFAULT" />
			<category android:name="android.intent.category.BROWSABLE" />
			<data android:scheme="junglesurvival" android:host="auth" android:path="/reset" />
		</intent-filter>
		"""

	func _get_name() -> String:
		return PLUGIN_NAME
