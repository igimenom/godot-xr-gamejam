shader_type canvas_item;

// Shader para efectos visuales de drogas

uniform vec4 effect_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);
uniform float distortion : hint_range(0.0, 0.1) = 0.0;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float time = 0.0;

// Función de ruido simple
float random(vec2 st) {
    return fract(sin(dot(st.xy, vec2(12.9898,78.233))) * 43758.5453123);
}

// Ruido de Perlin simplificado
float noise(vec2 st) {
    vec2 i = floor(st);
    vec2 f = fract(st);
    
    float a = random(i);
    float b = random(i + vec2(1.0, 0.0));
    float c = random(i + vec2(0.0, 1.0));
    float d = random(i + vec2(1.0, 1.0));
    
    vec2 u = f * f * (3.0 - 2.0 * f);
    
    return mix(a, b, u.x) + (c - a)* u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

void fragment() {
    vec2 uv = UV;
    
    // Distorsión ondulante (alcohol, LSD)
    if (distortion > 0.0) {
        float wave_x = sin(uv.y * 10.0 + time * 2.0) * distortion;
        float wave_y = cos(uv.x * 10.0 + time * 1.5) * distortion;
        uv.x += wave_x;
        uv.y += wave_y;
    }
    
    // Obtener color original
    vec4 color = texture(TEXTURE, uv);
    
    // Efecto de saturación (marijuana)
    if (intensity > 0.0) {
        // Aumentar saturación
        float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
        color.rgb = mix(vec3(gray), color.rgb, 1.0 + intensity);
    }
    
    // Aberración cromática (cocaína, LSD)
    if (intensity > 0.3) {
        float offset = distortion * 0.5;
        vec4 red_channel = texture(TEXTURE, uv + vec2(offset, 0.0));
        vec4 blue_channel = texture(TEXTURE, uv - vec2(offset, 0.0));
        color.r = red_channel.r;
        color.b = blue_channel.b;
    }
    
    // Ruido visual (LSD intenso)
    if (intensity > 0.5) {
        float noise_val = noise(uv * 100.0 + time * 10.0);
        color.rgb += vec3(noise_val) * 0.1 * intensity;
    }
    
    // Overlay de color (efecto general)
    color = mix(color, effect_color, effect_color.a);
    
    // Viñeta (alcohol)
    if (intensity > 0.2) {
        float vignette = smoothstep(0.8, 0.2, length(UV - vec2(0.5)));
        color.rgb *= mix(1.0, vignette, intensity * 0.5);
    }
    
    // Pulsación (cocaína)
    if (effect_color.b > 0.8) {  // Si es efecto de cocaína (color azulado)
        float pulse = sin(time * 5.0) * 0.1 + 0.9;
        color.rgb *= pulse;
    }
    
    // Cambio de colores caleidoscópico (LSD)
    if (intensity > 0.6) {
        float hue_shift = time * 0.5;
        // Rotación de color simple
        vec3 shifted = color.rgb;
        shifted.r = color.r * cos(hue_shift) - color.g * sin(hue_shift);
        shifted.g = color.r * sin(hue_shift) + color.g * cos(hue_shift);
        color.rgb = mix(color.rgb, shifted, (intensity - 0.6) * 2.0);
    }
    
    COLOR = color;
}
