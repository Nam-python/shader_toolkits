# shader_toolkits
- A shader helper that supports GLSL (OpenGL, Vulkan).
- Version: 0.2.0-dev.

## Features
- Diffuse: Lambert and Oren-Nayar.
- Specular: Phong, Blinn-Phong and Cook-Torrance BRDF.
- Other shading models: Toon, Cel.
- Fog: Linear, exponential an exponential squared fog.
- Attenuation: linear and quadratic attenuation.
- Spot light.

## Installation
- There are 3 ways to use `shader_toolkits.glsl`:
1. Copy and paste the functions that you need.
2. Use [stb_include.h](https://github.com/nothings/stb/blob/master/stb_include.h) to include `shader_toolkits.glsl` file.
3. If your graphics library is not OpenGL or Vulkan, you can use shader translators to translate into a new shader code:
- Warning: 
> Be careful with a few arguments that may be the same as reserved keywords of HLSL, MSL and WGSL.
> Example of function `float QuadraticAttenuation(float distance, float constant, float linear, float quadratic)`, you can see argument `linear` that is the same as `linear` keyword of HLSL.

## Example
- A small example of Lambert diffuse and Blinn-Phong specular in OpenGL 3.3:
```glsl
#version 330 core

// shader_toolkits.glsl implementation... 

in vec3 fragPos;
in vec4 fragColor;
in vec3 fragNormal;

uniform vec3 viewPos;
uniform vec3 lightPos;
uniform vec3 lightColor;
uniform vec3 ambientColor;

out vec4 finalColor;

void main()
{
    vec3 normal = normalize(fragNormal);
    vec3 lightDir = normalize(lightPos - fragPos);
    vec3 viewDir = normalize(viewPos - fragPos);

    vec3 color = 
        ambientColor +
        LambertDiffuse(normal, lightDir, lightColor) +
        BlinnPhongSpecular(normal, lightDir, viewDir, lightColor, 32.0);

    finalColor = vec4(color, 1.0);
}
```

## License
- This project is under by MIT license.