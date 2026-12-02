#=
figuras.jl — las figuras de «El modelo: energía y laplaciano en el intervalo» que se generan en Julia (en vez de con
TikZ: TikZJax no tiene la decoración `coil` de los muelles).

    julia Temas/P5_El_Modelo_Energia_y_Laplaciano_en_el_Intervalo/img/figuras.jl

Escribe, en esta carpeta:
  · muelles.svg   Un muelle de a a b (izquierda) y dos de la mitad de longitud, de a a x y de x a b (derecha)
                  (figura «fig-muelles»; el mismo dibujo que el TikZ original, img/tikz-1.tex en _antiguos/).
Sin paquetes: solo Julia.
=#

const LETRA = "font-family=\"'Latin Modern Roman','CMU Serif','Times New Roman',serif\""
const AZUL = "rgb(23,114,165)"                          # (azulpetroleo del original)
num(x) = string(round(x; digits = 2))

"Un SVG de `ancho`×`alto` puntos con el contenido dado; lo guarda junto a este fichero."
function guardar_svg(nombre, ancho, alto, contenido)
    f = joinpath(@__DIR__, nombre)
    write(f, """<svg xmlns="http://www.w3.org/2000/svg" width="$(num(ancho))pt" height="$(num(alto))pt" viewBox="0 0 $(num(ancho)) $(num(alto))">
    $contenido
    </svg>
    """)
    println("  ✓ ", nombre, " (", filesize(f) ÷ 1024, " KB)")
end

"""
    muelle(p, q; paso, amplitud, aspecto) -> Vector{Tuple{Float64,Float64}}

Los puntos de un muelle de `p` a `q` (como la decoración `coil` de TikZ): una hélice vista de lado, que avanza `paso`
por vuelta, con radio `amplitud`; `aspecto` es cuánto se ve de canto (lo que retrocede cada espira).
"""
function muelle(p, q; paso, amplitud, aspecto = 0.4)
    d = q .- p
    L = hypot(d...)
    u = d ./ L                                            # (a lo largo)
    n = (-u[2], u[1])                                     # (perpendicular)
    vueltas = max(1, round(Int, L / paso))
    pts = Tuple{Float64,Float64}[]
    for k in 0:40vueltas
        t = k / (40vueltas)                               # (0 → 1 a lo largo del muelle)
        θ = 2π * vueltas * t
        # (la espira, una circunferencia vista de lado: se separa del eje amplitud·sen θ y adelanta o atrasa
        # aspecto·amplitud·cos θ, lo que dibuja los bucles; en los extremos, nada: el muelle empieza en p y acaba en q)
        f = min(1.0, 8t, 8(1 - t))
        a = t * L + f * aspecto * amplitud * (1 - cos(θ))
        b = f * amplitud * sin(θ)
        push!(pts, (p[1] + a * u[1] + b * n[1], p[2] + a * u[2] + b * n[2]))
    end
    return pts
end

function figura_muelles()
    e = 1.1 * 28.4528                                     # (una unidad del dibujo: 1,1 cm, en puntos)
    desplazamiento = 6.3 / 1.1                            # (el segundo dibujo, 6,3 cm a la derecha)
    xmin, xmax, ymin, ymax = -0.75, desplazamiento + 4.6, -0.75, 3.1
    X(x) = (x - xmin) * e
    Y(y) = (ymax - y) * e
    io = IOBuffer()
    linea(p, q; color = "gray", ancho = 0.4, extra = "") =
        println(io, """<line x1="$(num(X(p[1])))" y1="$(num(Y(p[2])))" x2="$(num(X(q[1])))" y2="$(num(Y(q[2])))" stroke="$color" stroke-width="$ancho" $extra/>""")
    flecha(p, q) = (linea(p, q); println(io, """<path d="M$(num(X(q[1])))  $(num(Y(q[2])))""" *
        (p[2] == q[2] ? " l-4,-2 v4 z" : " l-2,4 h4 z") * """" fill="gray"/>"""))
    texto(x, y, s; ancla = "middle", dx = 0, dy = 0) =
        println(io, """<text x="$(num(X(x) + dx))" y="$(num(Y(y) + dy))" text-anchor="$ancla" font-size="10" $LETRA>$s</text>""")
    mat(s) = "<tspan font-style=\"italic\">$s</tspan>"
    trazo(pts) = println(io, """<polyline fill="none" stroke="$AZUL" stroke-width="0.8" stroke-linejoin="round" points="$(join(("$(num(X(x))),$(num(Y(y)))" for (x, y) in pts), " "))"/>""")
    punto(x, y) = println(io, """<circle cx="$(num(X(x)))" cy="$(num(Y(y)))" r="2" fill="black"/>""")
    paso, amplitud = 0.22 / 1.1, 0.16 / 1.1               # (segment length 2,2 mm y amplitude 1,6 mm, en unidades)
    for (x0, partido) in ((0.0, false), (desplazamiento, true))
        flecha((x0 - 0.3, 0.0), (x0 + 4.4, 0.0))
        flecha((x0, -0.3), (x0, 3.0))
        a, b, x = (x0, 0.6), (x0 + 4, 2.4), (x0 + 2, 2.1)
        if partido
            linea(a, b; extra = "stroke-dasharray=\"3 2\"")
            linea((x0 + 2, 0.0), x; extra = "stroke-dasharray=\"0.6 1.6\" stroke-linecap=\"round\"")
            trazo(muelle(a, x; paso, amplitud)); trazo(muelle(x, b; paso, amplitud))
            punto(x...); texto(x[1], x[2], mat("x"); dy = -6)
            texto(x0 + 2, 0, "½"; dy = 12)
        else
            trazo(muelle(a, b; paso, amplitud))
        end
        punto(a...); texto(a[1], a[2], mat("a"); ancla = "end", dx = -5, dy = 3.5)
        punto(b...); texto(b[1], b[2], mat("b"); ancla = "start", dx = 5, dy = 3.5)
        texto(x0, 0, "0"; dy = 12); texto(x0 + 4, 0, "1"; dy = 12)
    end
    guardar_svg("muelles.svg", (xmax - xmin) * e, (ymax - ymin) * e, String(take!(io)))
end

println("Figuras de «El modelo: energía y laplaciano en el intervalo»:")
figura_muelles()
