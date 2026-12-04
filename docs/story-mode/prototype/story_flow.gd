extends RefCounted

# Chapter 1 data and progression rules.
const STAGES = [
    {"title":"Reconocimiento","target":3,"combat":"Derrota a 3 guardianes","goal":"Avanza al campamento","coins":50,"gems":1,"next":"Camino al Campamento"},
    {"title":"Camino al Campamento","target":5,"combat":"Derrota a 5 enemigos","goal":"Llega al campamento","coins":75,"gems":2,"next":"El Centro del Campamento"},
    {"title":"El Centro del Campamento","target":1,"combat":"Derrota al comandante","goal":"Libera el camino a la salida","coins":100,"gems":3,"next":"La Ruta de Escape"},
    {"title":"La Ruta de Escape","target":7,"combat":"Derrota a 7 enemigos","goal":"Llega al punto de huida","coins":150,"gems":5,"next":"Más etapas próximamente"}
]

static func score(defeated: int, target: int, reached: bool) -> int:
    if defeated >= target and reached:
        return 3
    if reached and defeated > 0:
        return 2
    if reached or defeated >= target:
        return 1
    return 0
