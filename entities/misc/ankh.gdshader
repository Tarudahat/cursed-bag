shader_type canvas_item;

void vertex() {
	VERTEX.y -= abs(sin(TIME) * 60.0);
}
