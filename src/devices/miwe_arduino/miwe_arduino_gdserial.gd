extends Node3D
@export var serial_port: String = "/dev/tty.usbmodem2101"  # Arduino serial port
@export var baud_rate: int = 250000  # Baudrate
var wheel_distance: float = 0.6

#Global variable
var serial: GdSerial
var is_connected: bool = false
var current_speed: float = 0.0
var current_angular: float = 0.0


func _ready():
	serial = GdSerial.new()
	var ports = serial.list_ports()
	print("Available ports : ", ports)
	serial.set_port(serial_port)
	serial.set_baud_rate(baud_rate)

	if serial.open():
		is_connected = true
		print("[MiWe] Arduino connected to ", serial_port)
	else:
		print("[MiWe] Connection failed on ", serial_port)


func _physics_process(delta: float) -> void:
	if is_connected:
		while serial.bytes_available() > 0:
			var data = serial.readline()
			if data != "":
				process_arduino_data(data, delta)

	if Globals.player:
		Globals.player.set_linear_speed(current_speed)
		Globals.player.set_angular_speed(current_angular)


func process_arduino_data(line: String, _delta: float):
	var values = line.strip_edges().split("\t")
	if values.size() < 2:
		return
	var left_speed = float(values[0])
	var right_speed = float(values[1])

	current_speed = 4 * (left_speed + right_speed) * 0.5
	current_angular = (right_speed - left_speed) / (wheel_distance / 2)


# Cleaning at game close
func _exit_tree():
	if is_connected:
		serial.close()
	if Globals.player:
		Globals.player.set_linear_speed(0.0)
		Globals.player.set_angular_speed(0.0)
	print("[MiWe] Arduino déconnecté.")
