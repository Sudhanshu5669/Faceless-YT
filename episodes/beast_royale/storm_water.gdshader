shader_type spatial;
uniform float shot_time=0.0;
varying vec2 street;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.54);}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
float ring(vec2 p,float t){
	vec2 i=floor(p),f=fract(p);
	float k=hash(i),age=fract(t*(0.7+0.5*k)+k);
	vec2 anchor=vec2(hash(i+2.1),hash(i+4.8))*.66+.17;
	float d=length(f-anchor)-age*.34;
	return sin(d*120.0)*exp(-190.0*d*d)*(1.0-age);
}
float surface(vec2 p){
	return .0021*ring(p*5.5,shot_time)+.0014*ring(p*7.3+8.0,shot_time+.21)+.0016*sin(p.x*2.5+p.y*4.0+shot_time*2.1);
}
void vertex(){street=(MODEL_MATRIX*vec4(VERTEX,1.0)).xz;}
void fragment(){
	float substrate=noise(street*.7)*.58+noise(street*7.6)*.27+noise(street*37.0)*.15;
	float wet=smoothstep(.31,.62,noise(street*.43)+.18);
	float h=surface(street);
	NORMAL_MAP=vec3(.5+(surface(street+vec2(.014,0))-h)*50.0,.5+(surface(street+vec2(0,.014))-h)*50.0,1.0);
	ALBEDO=mix(vec3(.042,.052,.055),vec3(.10,.13,.122),substrate);
	ROUGHNESS=mix(.49,.119,wet);
	METALLIC=mix(.04,.43,wet);
	SPECULAR=.67;
}

