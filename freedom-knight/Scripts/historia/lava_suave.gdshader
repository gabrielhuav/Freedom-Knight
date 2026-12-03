// lava_suave.gdshader — Freedom Knight (Modo Historia)
// Dibuja la lava de un mapa a partir de una máscara suavizada:
//   mascara: R = pozas / ríos, G = grietas finas.
//   resplandor: versión desenfocada (canal B) para el brillo alrededor.
// Bordes orgánicos (ruido), lava que fluye, costra oscura en la orilla
// y pixelado de 2 px para que combine con el pixel art del mapa.
shader_type canvas_item;

uniform sampler2D mascara : filter_linear, repeat_disable;
uniform sampler2D resplandor : filter_linear, repeat_disable;
uniform vec2 tam_mundo = vec2(1024.0, 1024.0);
uniform float tam_pixel = 2.0;

const vec3 C_ORILLA = vec3(0.10, 0.05, 0.07);
const vec3 C_COSTRA = vec3(0.32, 0.07, 0.06);
const vec3 C_ROJO = vec3(0.66, 0.15, 0.06);
const vec3 C_NARANJA = vec3(0.94, 0.42, 0.09);
const vec3 C_AMARILLO = vec3(1.00, 0.74, 0.22);
const vec3 C_BLANCO = vec3(1.00, 0.94, 0.62);

// Hash sin sin(): estable en GPU móviles y sin cuadros con coordenadas grandes.
float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * ruido(p);
		p = p * 2.03 + vec2(17.0, 9.0);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	// Pixelado: todo se calcula en bloques de `tam_pixel` unidades de mundo.
	vec2 mundo = UV * tam_mundo;
	vec2 m = floor(mundo / tam_pixel) * tam_pixel + tam_pixel * 0.5;
	vec4 mask = texture(mascara, m / tam_mundo);

	float borde = (fbm(m * 0.012) - 0.5) * 0.55;
	float poza = mask.r + borde;
	float grieta = mask.g + (fbm(m * 0.04 + 40.0) - 0.5) * 0.22;
	float brillo = texture(resplandor, m / tam_mundo).b;

	vec4 color = vec4(0.0);

	// Resplandor cálido sobre la roca cercana.
	float halo = smoothstep(0.05, 0.6, brillo) * 0.32;
	halo *= 0.75 + 0.25 * sin(TIME * 1.7 + fbm(m * 0.01) * 6.0);
	color = vec4(C_NARANJA, halo);

	// Grietas: línea encendida con borde rojo oscuro.
	if (grieta > 0.30) {
		color = vec4(C_ROJO * 0.8, 0.85);
	}
	if (grieta > 0.42) {
		float pulso = fbm(m * 0.05 + vec2(0.0, -TIME * 0.6));
		color = vec4(pulso > 0.55 ? C_AMARILLO : C_NARANJA, 1.0);
	}

	// Pozas y río.
	if (poza > 0.42) {
		color = vec4(C_ORILLA, 1.0); // orilla de roca quemada
	}
	if (poza > 0.50) {
		vec2 flujo = vec2(TIME * 0.035, TIME * 0.012);
		float costra = fbm(m * 0.02 + flujo);
		float calor = fbm(m * 0.022 - flujo * 2.2);
		float vetas = fbm(m * 0.035 + vec2(TIME * 0.08, 0.0));
		vec3 c;
		if (calor > 0.66) c = C_AMARILLO;
		else if (calor > 0.42) c = C_NARANJA;
		else c = C_ROJO;
		// Vetas brillantes finas que se mueven.
		if (abs(vetas - 0.5) < 0.012) c = calor > 0.5 ? C_BLANCO : C_AMARILLO;
		// Placas de costra oscura que flotan (no en la orilla).
		if (costra > 0.64 && poza > 0.68) c = costra > 0.70 ? C_COSTRA * 0.8 : C_COSTRA;
		// Orilla encendida justo dentro del borde.
		if (poza < 0.55) c = C_AMARILLO;
		color = vec4(c, 1.0);
	}
	COLOR = color;
}
