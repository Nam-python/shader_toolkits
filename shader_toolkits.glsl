// FRAGMENT SHADER FUNCTIONS

// Diffuse
vec3 LambertDiffuse(vec3 normal, vec3 lightDir, vec3 lightColor);
vec3 OrenNayarDiffuse(vec3 normal, vec3 lightDir, vec3 viewDir, vec3 lightColor, float roughness);

// Basic specular (Phong and Blinn-Phong)
vec3 PhongSpecular(vec3 normal, vec3 lightDir, vec3 viewDir, vec3 lightColor, float shininess);
vec3 BlinnPhongSpecular(vec3 normal, vec3 lightDir, vec3 viewDir, vec3 lightColor, float shininess);

// Advanced specular (Cook-Torrance)
vec3 FresnelSchlick(float cosTheta, vec3 F0);
vec3 FresnelSchlickRoughness(float cosTheta, vec3 F0, float roughness);
float DistributionGGX(vec3 normal, vec3 halfVector, float roughness);
float GeometrySchlickGGX(float NdotV, float roughness);
float GeometrySmith(vec3 normal, vec3 viewDir, vec3 lightDir, float roughness);
vec3 CookTorranceBRDF(vec3 normal, vec3 viewDir, vec3 lightDir, vec3 albedo, float roughness, float metalness);

// Other shading models
vec3 CelShading(vec3 color, float levels);
vec3 ToonShading(vec3 color, vec3 normal, vec3 lightDir, vec3 lightColor, float threshold);

// Attenuation
float LinearAttenuation(float distance, float start, float end);
float QuadraticAttenuation(float distance, float constant, float linear, float quadratic);

// Type(s) of lights
float SpotLight(vec3 lightTarget, float innerCutoff, float outerCutoff); // innerCutoff and outerCutoff must be degrees, not radians.

// Fog
vec3 LinearFog(vec3 color, vec3 fogColor, float distance, float start, float end);
vec3 ExponentialFog(vec3 color, vec3 fogColor, float distance, float density);
vec3 ExponentialSquaredFog(vec3 color, vec3 fogColor, float distance, float density);

// ==============
// IMPLEMENTATION
// ==============

// Diffuse
vec3 LambertDiffuse(vec3 normal, vec3 lightDir, vec3 lightColor)
{
    float NdotL = max(dot(normal, lightDir), 0.0);
    return lightColor * NdotL;
}
vec3 OrenNayarDiffuse(vec3 normal, vec3 lightDir, vec3 viewDir, vec3 lightColor, float roughness)
{
    float NdotL = max(dot(normal, lightDir), 0.0);
    float NdotV = max(dot(normal, viewDir), 0.0);

    float roughnessSquared = roughness * roughness;

    float A = 1.0 - roughnessSquared /
        (2.0 * (roughnessSquared + 0.33));

    float B = 0.45 * roughnessSquared /
        (roughnessSquared + 0.09);

    float theta_i = acos(clamp(NdotL, 0.0, 1.0));
    float theta_r = acos(clamp(NdotV, 0.0, 1.0));

    float alpha = max(theta_i, theta_r);
    float beta = min(theta_i, theta_r);

    float cosPhi = max(
        0.0,
        (dot(lightDir, viewDir) - NdotL * NdotV) /
        max(
            sqrt(1.0 - NdotL * NdotL) *
            sqrt(1.0 - NdotV * NdotV),
            0.0001
        )
    );

    float C = cosPhi * sin(alpha) * tan(beta);

    float orenNayar = A + B * C;

    return lightColor * NdotL * orenNayar;
}

// Basic specular (Phong and Blinn-Phong)
vec3 PhongSpecular(vec3 normal, vec3 lightDir, vec3 viewDir, vec3 lightColor, float shininess)
{
    vec3 reflectDir = reflect(-lightDir, normal);
    float RdotV = max(dot(reflectDir, viewDir), 0.0);
    float specularFactor = pow(RdotV, shininess);
    return lightColor * specularFactor;
}
vec3 BlinnPhongSpecular(vec3 normal, vec3 lightDir, vec3 viewDir, vec3 lightColor, float shininess)
{
    vec3 halfVector = normalize(lightDir + viewDir);
    float NdotH = max(dot(normal, halfVector), 0.0);
    float specularFactor = pow(NdotH, shininess);
    return lightColor * specularFactor;
}

// Advanced specular (Cook-Torrance)
const float PI = 3.14159265359;
const float PBR_EPSILON = 0.0001;

vec3 FresnelSchlick(float cosTheta, vec3 F0)
{
    float x = clamp(1.0 - cosTheta, 0.0, 1.0);
    float x2 = x * x;
    float x5 = x2 * x2 * x;

    return F0 + (1.0 - F0) * x5;
}

vec3 FresnelSchlickRoughness(float cosTheta, vec3 F0, float roughness)
{
    vec3 F90 = max(vec3(1.0 - roughness), F0);

    float x = clamp(1.0 - cosTheta, 0.0, 1.0);
    float x2 = x * x;

    return F0 + (F90 - F0) * x2 * x2 * x;
}

float DistributionGGX(vec3 normal, vec3 halfVector, float roughness)
{
    float NdotH = max(dot(normal, halfVector), 0.0);

    float alpha = roughness * roughness;
    float alpha2 = alpha * alpha;

    float NdotH2 = NdotH * NdotH;

    float denom = NdotH2 * (alpha2 - 1.0) + 1.0;

    return alpha2 / max(PI * denom * denom, PBR_EPSILON);
}

float GeometrySchlickGGX(float NdotV, float roughness)
{
    float r = roughness + 1.0;
    float k = (r * r) / 8.0;

    return NdotV / max(NdotV * (1.0 - k) + k, PBR_EPSILON);
}

float GeometrySmith(vec3 normal, vec3 viewDir, vec3 lightDir, float roughness)
{
    float NdotV = max(dot(normal, viewDir), 0.0);
    float NdotL = max(dot(normal, lightDir), 0.0);

    float G_V = GeometrySchlickGGX(NdotV, roughness);
    float G_L = GeometrySchlickGGX(NdotL, roughness);

    return G_V * G_L;
}

vec3 CookTorranceBRDF(vec3 normal, vec3 viewDir, vec3 lightDir, vec3 albedo, float roughness, float metalness)
{
    normal = normalize(normal);
    viewDir = normalize(viewDir);
    lightDir = normalize(lightDir);

    roughness = clamp(roughness, 0.045, 1.0);
    metalness = clamp(metalness, 0.0, 1.0);

    float NdotV = max(dot(normal, viewDir), 0.0);
    float NdotL = max(dot(normal, lightDir), 0.0);

    if (NdotV <= 0.0 || NdotL <= 0.0)
        return vec3(0.0);

    vec3 halfVector = normalize(viewDir + lightDir);

    float VdotH = max(dot(viewDir, halfVector), 0.0);

    // Base reflectivity
    vec3 F0 = mix(vec3(0.04), albedo, metalness);

    // Fresnel
    vec3 F = FresnelSchlick(VdotH, F0);

    // Normal distribution
    float D = DistributionGGX(normal, halfVector, roughness);

    // Geometry
    float G = GeometrySmith(normal, viewDir, lightDir, roughness);

    // Specular BRDF
    vec3 specular = (D * G * F) / max(4.0 * NdotV * NdotL, PBR_EPSILON);

    // Energy-conserving diffuse
    vec3 kD = (vec3(1.0) - F) * (1.0 - metalness);

    vec3 diffuse = kD * albedo / PI;

    return diffuse + specular;
}

// Other shading models
vec3 CelShading(vec3 color, float levels)
{
    return floor(color * levels) / levels;
}
vec3 ToonShading(vec3 color, vec3 normal, vec3 lightDir, vec3 lightColor, float threshold)
{
    float NdotL = dot(normal, lightDir);
    if (NdotL > threshold)
        return lightColor * color;
    else
        return vec3(0.0);
}

// Attenuation
float LinearAttenuation(float distance, float start, float end)
{
    if (start == end) return 1.0;
    return clamp(1.0 - (distance - start) / (end - start), 0.0, 1.0);
}
float QuadraticAttenuation(float distance, float constant, float linear, float quadratic)
{
    return 1.0 / (constant + linear * distance + quadratic * distance * distance);
}

// Type(s) of light
float SpotLight(vec3 spotDir, vec3 lightDir, float innerCutoff, float outerCutoff)
{
    float theta = dot(spotDir, lightDir);
    float innerCutoff_ = cos(radians(innerCutoff));
    float outerCutoff_ = cos(radians(outerCutoff));

    float epsilon = innerCutoff_ - outerCutoff_;
    float spotIntensity = clamp((theta - outerCutoff) / max(epsilon, 0.0001), 0.0, 1.0);

    return spotIntensity;
}

// Fog
vec3 LinearFog(vec3 color, vec3 fogColor, float distance, float start, float end)
{
    if (start == end) return mix(fogColor, color, 0.0);
    float fogFactor = clamp((end - distance) / (end - start), 0.0, 1.0);
    return mix(fogColor, color, fogFactor);
}
vec3 ExponentialFog(vec3 color, vec3 fogColor, float distance, float density)
{
    if (density == 0.0) return mix(fogColor, color, 0.0);
    float fogFactor = exp(-density * distance);
    return mix(fogColor, color, fogFactor);
}
vec3 ExponentialSquaredFog(vec3 color, vec3 fogColor, float distance, float density)
{
    if (density == 0.0) return mix(fogColor, color, 0.0);
    float fogFactor = exp(-density * density * distance * distance);
    return mix(fogColor, color, fogFactor);
}
