# shader_toolkits
- A shader helper that supports GLSL (OpenGL, Vulkan).
- Version: 0.1.0.
- You can use your shader translators to translate GLSL codes to HLSL, MSL or WGSL whatever you want.
- Warning: 
> Be careful with a few arguments that may be the same as reserved keywords of HLSL, MSL and WGSL.
> Example of function `float QuadraticAttenuation(float distance, float constant, float linear, float quadratic)`, you can see argument `linear` that is the same as `linear` keyword of HLSL.

## Features
- Diffuse: Lambert and Oren-Nayar.
- Specular: Phong, Blinn-Phong and Cook-Torrance BRDF.
- Other shading models: Toon, Cel.
- Fog: Linear, exponential an exponential squared fog.
- Attenuation: linear and quadratic attenuation.

## License
- This project is under by MIT license.