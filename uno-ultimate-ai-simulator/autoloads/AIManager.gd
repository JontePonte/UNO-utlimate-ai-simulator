extends Node

# --- MEGAFONEN ---
@warning_ignore("unused_signal")
signal ai_node_executing(node_name: String)

# --- NY MEGAFON: Hjärntransplantation! ---
@warning_ignore("unused_signal")
signal ai_profile_saved(file_name: String, new_data: Dictionary)

const AI_FOLDER_PATH = "user://ai_profiles/"
const BUILTIN_FOLDER_PATH = "res://ai_profiles/"
var file_to_edit: String = ""
var built_in_files: Array[String] = [] # Håller koll på vilka som är inbyggda


func _ready():
	_ensure_ai_folder_exists()

func _ensure_ai_folder_exists():
	var user_dir = DirAccess.open("user://")
	
	# 1. Skapa mappen om den inte finns
	if not user_dir.dir_exists("ai_profiles"):
		user_dir.make_dir("ai_profiles")
		
	built_in_files.clear()
		
	# 2. Öppna res:// och loopa igenom alla dina standard-AI:s
	var res_dir = DirAccess.open(BUILTIN_FOLDER_PATH)
	if res_dir:
		res_dir.list_dir_begin()
		var file_name = res_dir.get_next()
		
		while file_name != "":
			if not res_dir.current_is_dir() and file_name.ends_with(".json"):
				# Spara namnet så vi vet att detta är en Built-in!
				built_in_files.append(file_name)
				
				var dest_path = AI_FOLDER_PATH + file_name
				var source_path = BUILTIN_FOLDER_PATH + file_name
				
				# 3. Den magiska kollen: Finns just DEN HÄR filen i user://?
				if not FileAccess.file_exists(dest_path):
					# Nej? Då kopierar vi över den!
					var file_to_copy = FileAccess.open(source_path, FileAccess.READ)
					var content = file_to_copy.get_as_text()
					file_to_copy.close()
					
					var new_file = FileAccess.open(dest_path, FileAccess.WRITE)
					new_file.store_string(content)
					new_file.close()
					
			file_name = res_dir.get_next()
		res_dir.list_dir_end()

# Returnerar ett färdigt visningsnamn. Sätt include_builtin_tag till false för rent namn i spelet!
func get_display_name(file_name: String, include_builtin_tag: bool = true) -> String:
	var clean_name = file_name.replace(".json", "").replace("_", " ").capitalize()
	
	# Ta bort eventuell "(Built-in)" om den råkar finnas i själva filnamnet
	clean_name = clean_name.replace(" (Built-in)", "").replace("(Built-in)", "").strip_edges()
	
	# Lägg till (Built-in) bara om vi ber om det
	if include_builtin_tag and is_builtin(file_name):
		return clean_name + " (Built-in)"
		
	return clean_name

# Hjälpfunktion för att avgöra om en fil är Built-in
func is_builtin(file_name: String) -> bool:
	var lower_name = file_name.to_lower()
	return (
		file_name in built_in_files
		or "built-in" in lower_name
		or lower_name in ["standard.json", "aggressive.json", "always draw.json", "always_draw.json"]
	)

# Bestämmer exakt ordning för de inbyggda AI:erna (lägst nummer hamnar högst upp)
func get_sort_priority(file_name: String) -> int:
	# 1. Om det INTE är en äkta inbyggd fil (t.ex. en kopia) -> skicka ner bland elevernas AI:er direkt!
	if not is_builtin(file_name):
		return 100
		
	var lower_name = file_name.to_lower()
	
	if "standard" in lower_name:
		return 0 # Högst upp!
	elif "aggressive" in lower_name:
		return 1 # Tvåa!
	elif "always draw" in lower_name or "always_draw" in lower_name:
		return 2 # Trea!
	else:
		return 3 # Eventuella andra inbyggda AI:er i framtiden

# En bonus-funktion! Alla andra scener kan anropa denna för att få en färdigsorterad lista på filer.
func get_all_ai_files() -> Array[String]:
	var ai_files: Array[String] = []
	var dir = DirAccess.open(AI_FOLDER_PATH)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				ai_files.append(file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
		
	# Sortera först efter prioritet, och därefter i bokstavsordning
	ai_files.sort_custom(func(a: String, b: String):
		var prio_a = get_sort_priority(a)
		var prio_b = get_sort_priority(b)
		
		if prio_a != prio_b:
			return prio_a < prio_b
		else:
			return get_display_name(a, false).naturalnocasecmp_to(get_display_name(b, false)) < 0
	)
	
	return ai_files
