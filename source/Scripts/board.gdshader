shader_type canvas_item;

 

uniform float strength : hint_range(0.0, 1.0) = 0.4;
uniform float speed : hint_range(0.0, 2.0) = 0.333;

vec3 uniformify(in vec3 init){
	float average = (init.x+init.y+init.z) / 3.0;
	return vec3(init.x * 0.9 + average, init.y * 0.9 + average, init.x * 0.9 + average);
}

vec3 convert(in vec3 init){
	if (init.r > 0.5 && init.b * init.g < 0.25){ //red
		return vec3(1.0, 0.2, 0.2);
	}
	if (init.b > 0.5 && init.r * init.g < 0.25){//blue
		return vec3(0.2, 0.2, 1.0);
	}
	if (init.g > 0.5 && init.r * init.b < 0.25){//green
		return vec3(0.2, 1.0, 0.2);
		
	}
	return init;
}

void fragment() {
  float t = TIME * speed;

 

  vec3 col = vec3(0.0);
      vec2 res=1.0/SCREEN_PIXEL_SIZE;

 

  // Convert SCREEN_UV to range [-1, 1], centering it
  vec2 pos = SCREEN_UV * 2.0 - 1.0;
      // Preserve aspect ratio manually using the screen resolution uniform
  pos.y *= (res.y / res.x);
      pos *= 4.0; // Scale up for a larger effect

 

  for (float k = 1.0; k < 7.0; k += 1.0) { 
    pos.x += strength * sin(2.0 * t + k * 1.5 * pos.y) + t * 0.5;
    pos.y += strength * cos(2.0 * t + k * 1.5 * pos.x);
  }

 

  // Color calculation using time and position
  col += 0.5 + 0.5 * cos(TIME + pos.xyx + vec3(0.0, 2.0, 4.0));

 

  // Gamma correction
  col = pow(col, vec3(0.4545));

 //convert to monochrome
 float brightness = (col.r+col.g+col.b)/3.0 / 2.0;
 //ee38ff=238, 56, 255
 //col = vec3((238.0/255.0*brightness), (56.0/255.0*brightness), brightness) * 0.25; //constant factor is for lower brightness
  // Set final output
  COLOR.rgb = (convert(uniformify(col))) * brightness;

	
  COLOR.a = 1.0;
}