extends GraphNode

@onready var dropdown = $OptionDropdown

func _ready():
	dropdown.clear()
	
	dropdown.add_item("90%")  # Index 0
	dropdown.add_item("80%")  # Index 1
	dropdown.add_item("70%")  # Index 2
	dropdown.add_item("60%")
	dropdown.add_item("50%")
	dropdown.add_item("40%")
	dropdown.add_item("30%")
	dropdown.add_item("20%")
	dropdown.add_item("10%")
	
	# Sätt portarna (Röd Condition: Vänster IN Vit. Höger UT Grön/Röd)
	set_slot(0, true, 0, Color.WHITE, true, 0, Color.GREEN)
	set_slot(1, false, 0, Color.WHITE, true, 0, Color.RED)
