shader_type canvas_item;

// 遮罩的基础颜色（默认淡白色）
uniform vec4 base_color : source_color = vec4(1.0, 1.0, 1.0, 0.3);
// 狗叫时的颜色（更深的颜色，默认稍微发黑）
uniform vec4 active_color : source_color = vec4(0.5, 0.5, 0.5, 0.8);
// 0.0 到 1.0，控制当前深色的程度
uniform float active_intensity : hint_range(0.0, 1.0) = 0.0;
// 圆形的半径（0.1 到 0.8 之间，越大圆圈越小，边缘越厚）
uniform float radius : hint_range(0.1, 1.0) = 0.5;
// 边缘的平滑度（越小边缘越硬）
uniform float softness : hint_range(0.001, 1.0) = 0.4;

void fragment() {
    // UV 坐标范围是 (0.0, 0.0) 到 (1.0, 1.0)，中心点是 (0.5, 0.5)
    // 计算当前像素到屏幕中心的距离
    float dist = distance(UV, vec2(0.5));
    
    // 将距离映射为透明度：
    // 距离中心越近（dist < radius），透明度越低（看不见）
    // 距离中心越远（dist > radius），透明度越高（遮罩显现）
    float alpha = smoothstep(radius, radius + softness, dist);
    
    // 混合颜色：根据 active_intensity 把 base_color 渐变到 active_color
    vec3 final_rgb = mix(base_color.rgb, active_color.rgb, active_intensity);
    // 透明度也可以随着深色程度稍微变深
    float final_alpha = mix(base_color.a, active_color.a, active_intensity) * alpha;
    
    COLOR = vec4(final_rgb, final_alpha);
}