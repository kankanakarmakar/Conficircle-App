#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec2 uCenter;
uniform float uRadius;
uniform float uRibbonProgress;
uniform float uMorphProgress;
uniform float uGlowIntensity;
uniform float uTime;

out vec4 fragColor;

float hash21(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash21(i);
  float b = hash21(i + vec2(1.0, 0.0));
  float c = hash21(i + vec2(0.0, 1.0));
  float d = hash21(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.55;
  for (int i = 0; i < 3; i++) {
    v += a * noise(p);
    p = p * 2.03 + vec2(7.1, 13.4);
    a *= 0.5;
  }
  return v;
}

float ribbonField(
  vec2 uv,
  vec2 startPt,
  vec2 endPt,
  float arcDir,
  float progress,
  float seed
) {
  if (progress <= 0.001) return 0.0;
  vec2 head = mix(startPt, endPt, progress);
  vec2 dir = endPt - startPt;
  float len = max(length(dir), 0.001);
  vec2 fwd = dir / len;
  vec2 perp = vec2(-fwd.y, fwd.x);

  vec2 rel = uv - startPt;
  float along = dot(rel, fwd) / len;
  float headNorm = clamp(progress, 0.02, 1.0);
  if (along < -0.15 || along > headNorm + 0.14) return 0.0;

  float n = fbm(uv * 2.6 + vec2(seed, uTime * 0.35 + along * 2.2)) - 0.5;
  float wave = sin(along * 7.2 + seed * 3.1 + uTime * 1.1) * 0.08 + n * 0.14;
  float curvePull = sin(clamp(along, 0.0, 1.0) * 3.14159) * 0.12 * arcDir;

  float dist = abs(dot(rel, perp) - (wave + curvePull));
  float headDist = length(uv - head);

  float tailFade = smoothstep(0.0, 0.25, along) * (1.0 - smoothstep(headNorm - 0.06, headNorm + 0.09, along));
  float width = mix(0.06, 0.024, clamp(along, 0.0, 1.0));
  float core = exp(-(dist * dist) / (width * width)) * tailFade;
  float tipGlow = exp(-(headDist * headDist) / 0.004) * smoothstep(0.0, 0.2, progress);
  return clamp(core * 0.85 + tipGlow * 0.55, 0.0, 1.0);
}

void main() {
  vec2 px = FlutterFragCoord().xy;
  vec2 uv = (px - uCenter) / max(uRadius, 1.0);

  float n1 = fbm(uv * 2.2 + vec2(uTime * 0.12, -uTime * 0.09));
  float n2 = fbm(uv * 3.1 + vec2(-uTime * 0.10, uTime * 0.14));

  float p = uRibbonProgress;
  float rTopWarm = ribbonField(uv, vec2(-0.55, -2.55), vec2(-0.72, 0.18), -1.0, clamp(p * 1.15, 0.0, 1.0), 1.3);
  float rLeftWarm = ribbonField(uv, vec2(-2.60, 0.35), vec2(0.15, 0.78), 1.0, clamp((p - 0.05) * 1.18, 0.0, 1.0), 3.7);
  float rRightCool = ribbonField(uv, vec2(2.60, -0.58), vec2(-0.10, -0.78), -1.0, clamp((p - 0.12) * 1.22, 0.0, 1.0), 5.9);
  float rBotCool = ribbonField(uv, vec2(0.70, 2.55), vec2(0.75, -0.15), 1.0, clamp((p - 0.18) * 1.25, 0.0, 1.0), 8.1);

  float ribbonVis = (1.0 - smoothstep(0.35, 0.95, uMorphProgress));
  float warmRibbon = clamp(rTopWarm + rLeftWarm, 0.0, 1.0) * ribbonVis;
  float coolRibbon = clamp(rRightCool + rBotCool, 0.0, 1.0) * ribbonVis;

  vec2 warmPos = uv - vec2(-0.68, -0.64) + (n1 - 0.5) * 0.22;
  vec2 coolPos = uv - vec2(0.68, 0.52) + (n2 - 0.5) * 0.22;
  float warmPlume = exp(-dot(warmPos, warmPos) * 2.2) * uGlowIntensity * 0.52;
  float coolPlume = exp(-dot(coolPos, coolPos) * 2.2) * uGlowIntensity * 0.52;

  float warmAlpha = clamp(warmRibbon * 0.78 + warmPlume, 0.0, 0.85);
  float coolAlpha = clamp(coolRibbon * 0.78 + coolPlume, 0.0, 0.85);

  // Strict ConfiCircle brand colours: #F2432C (Coral-Red) & #4475D7 (Light Blue)
  vec3 coralRed = vec3(0.949, 0.263, 0.173);
  vec3 lightBlue = vec3(0.267, 0.459, 0.843);

  vec3 rgb = coralRed * warmAlpha + lightBlue * coolAlpha;
  float alpha = clamp(warmAlpha + coolAlpha * (1.0 - warmAlpha * 0.5), 0.0, 0.9);
  fragColor = vec4(rgb, alpha);
}
