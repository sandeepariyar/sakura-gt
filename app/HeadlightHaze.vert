VARYING vec3 proxyPosition;
void MAIN() { POSITION = MODELVIEWPROJECTION_MATRIX * vec4(VERTEX, 1.0);  proxyPosition = VERTEX * .02; }