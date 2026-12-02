#=
figuras.jl — las figuras de «Ejemplos de IFS. Conjuntos autosimilares y autoafines» que se generan en Julia (en vez de con TikZ: eran demasiado
grandes para convertirlas a SVG en el navegador).

    julia Temas/Ejemplos_de_ifs_Conjuntos_Autosimilares_y_Autoafines/img/figuras.jl

Escribe, en esta carpeta:
  · takagi_familia.svg  La curva de Takagi y sus parientes: las gráficas de T_d(x) = Σ dᵏ dist(2ᵏx, ℤ), el atractor del
                        IFS {w₁, w₂} con el factor vertical ½ cambiado por d (figura «fig-takagi2»).
  · helecho_caos.svg    El helecho de Barnsley por el juego del caos, cada punto con el color de la aplicación usada
                        (figura «fig-helecho», (e)).
Sin paquetes: solo Julia y Random (con semilla: la figura sale siempre igual).
=#
using Random

const CM = 28.4528                         # (puntos por centímetro: las medidas, como en el TikZ original)
const LETRA = "font-family=\"'Latin Modern Roman','CMU Serif','Times New Roman',serif\""

num(x) = string(round(x; digits = 2))
"Un color de xcolor («azul al 70 % con negro»): la mezcla con el negro."
mezcla(r, g, b, p) = "rgb($(round(Int, 255r * p)),$(round(Int, 255g * p)),$(round(Int, 255b * p)))"

"Un SVG de `ancho`×`alto` puntos con el contenido dado; lo guarda junto a este fichero."
function guardar_svg(nombre, ancho, alto, contenido)
    f = joinpath(@__DIR__, nombre)
    write(f, """<svg xmlns="http://www.w3.org/2000/svg" width="$(num(ancho))pt" height="$(num(alto))pt" viewBox="0 0 $(num(ancho)) $(num(alto))">
    $contenido
    </svg>
    """)
    println("  ✓ ", nombre, " (", filesize(f) ÷ 1024, " KB)")
end

# ── La familia de Takagi ─────────────────────────────────────────────────────────────────────────────────────────────
"dist(x, ℤ): la distancia al entero más cercano (el «tejado» de la curva de Takagi)."
dist_entero(x) = abs(x - round(x))

"""
    takagi(x, d, n) -> Float64

La suma parcial `Σ_{k=0}^{n-1} dᵏ dist(2ᵏx, ℤ)`: la gráfica de `E_n = F^{(n)}(E_0)` para el IFS
`w₁(x,y) = (x/2, x/2 + d·y)`, `w₂(x,y) = (x/2 + 1/2, -x/2 + d·y + 1/2)`. En los puntos `k/2ⁿ` es ya el valor exacto
del atractor `T_d` (los términos siguientes se anulan).
"""
takagi(x, d, n) = sum(d^k * dist_entero(2^k * x) for k in 0:n-1)

function figura_takagi()
    n = 11                                               # (2¹¹ + 1 puntos por curva)
    ex, ey = 6CM, 3CM                                    # (una unidad: 6 cm de ancho, 3 cm de alto)
    curvas = [(1 / 4, "rgb(128,128,128)", "d = ¼ (parábola)"), (1 / 2, "black", "d = ½ (Takagi)"),
              (0.6, mezcla(0, 0, 1, 0.7), "d = 0.6"), (0.7, mezcla(1, 0, 0, 0.7), "d = 0.7")]
    alto_max = maximum(takagi(k / 2^n, 0.7, n) for k in 0:2^n)
    m = 8.0                                              # (margen)
    ancho, alto = ex * 1.05 + 92, ey * alto_max + 2m + 12
    X(x) = m + x * ex
    Y(y) = m + ey * alto_max - y * ey
    io = IOBuffer()
    println(io, """<line x1="$(num(X(0)))" y1="$(num(Y(0)))" x2="$(num(X(1)))" y2="$(num(Y(0)))" stroke="rgb(191,191,191)" stroke-width="0.4"/>""")
    for (d, color, _) in curvas
        puntos = join(("$(num(X(k / 2^n))),$(num(Y(takagi(k / 2^n, d, n))))" for k in 0:2^n), " ")
        println(io, """<polyline fill="none" stroke="$color" stroke-width="0.35" stroke-linejoin="round" points="$puntos"/>""")
    end
    for (x, t) in ((0, "0"), (1, "1"))
        println(io, """<text x="$(num(X(x)))" y="$(num(Y(0) + 9))" font-size="7" text-anchor="middle" $LETRA>$t</text>""")
    end
    for (i, (_, color, etiqueta)) in enumerate(curvas)                       # (las etiquetas, a la derecha, de arriba abajo)
        d, resto = split(etiqueta, " = "; limit = 2)
        println(io, """<text x="$(num(X(1.05)))" y="$(num(Y(1.0 - 0.2i) + 3))" font-size="10" fill="$color" $LETRA><tspan font-style="italic">$d</tspan> = $resto</text>""")
    end
    guardar_svg("takagi_familia.svg", ancho, alto, String(take!(io)))
end

# ── El helecho de Barnsley por el juego del caos ─────────────────────────────────────────────────────────────────────
"Las cuatro aplicaciones afines del helecho, `f(u) = L·u + b`, como (L, b)."
const HELECHO = [([0.0 0.0; 0.0 0.16], [0.0, 0.0]),
                 ([0.85 0.04; -0.04 0.85], [0.0, 1.6]),
                 ([0.20 -0.26; 0.23 0.22], [0.0, 1.6]),
                 ([-0.15 0.28; 0.26 0.24], [0.0, 0.44])]
const PROBABILIDADES = [0.01, 0.85, 0.07, 0.07]          # (las de Barnsley)

"Elige una aplicación al azar con las probabilidades dadas (el índice j)."
function elegir(rng, p)
    r, acumulada = rand(rng), 0.0
    for (j, pj) in enumerate(p)
        acumulada += pj
        r < acumulada && return j
    end
    return length(p)
end

"""
    juego_del_caos(aplicaciones, p, n; semilla, descartar) -> Vector{Tuple{Vector{Float64}, Int}}

Los puntos `x_{k+1} = f_j(x_k)` de la órbita, cada uno con la aplicación `j` que lo produjo. Los `descartar` primeros
no se guardan (la órbita aún se está acercando al atractor).
"""
function juego_del_caos(aplicaciones, p, n; semilla = 2027, descartar = 20)
    rng = MersenneTwister(semilla)
    x = [0.0, 0.0]
    puntos = Tuple{Vector{Float64}, Int}[]
    for k in 1:n+descartar
        j = elegir(rng, p)
        L, b = aplicaciones[j]
        x = L * x + b
        k > descartar && push!(puntos, (x, j))
    end
    return puntos
end

function figura_helecho()
    e = 0.55CM                                           # (una unidad del plano: 0.55 cm)
    lado = 0.035e                                        # (cada punto, un cuadradito)
    colores = [mezcla(0, 0, 1, 0.6), mezcla(1, 0, 0, 0.65), mezcla(0, 1, 0, 0.45), mezcla(1, 0.5, 0, 0.85)]
    puntos = juego_del_caos(HELECHO, PROBABILIDADES, 7000)
    xmin, xmax = -2.3, 2.8
    m = 6.0
    ancho, alto = (xmax - xmin) * e + 2m + 118, 10.1e + 2m
    X(x) = m + (x - xmin) * e
    Y(y) = m + 10.1e - y * e
    io = IOBuffer()
    for j in 1:4                                         # (un trazado por color: «M x y h l v l h -l z» por punto)
        trazos = join(("M$(num(X(u[1])))" * " $(num(Y(u[2]) - lado))h$(num(lado))v$(num(lado))h-$(num(lado))z" for (u, i) in puntos if i == j))
        println(io, """<path fill="$(colores[j])" d="$trazos"/>""")
    end
    for (u, texto) in (([2.656, 9.959], "punta: punto fijo de <tspan font-style=\"italic\">f</tspan><tspan font-size=\"7\" dy=\"2\">2</tspan>"),
                       ([0.0, 0.0], "punto fijo de <tspan font-style=\"italic\">f</tspan><tspan font-size=\"7\" dy=\"2\">1</tspan>"))
        println(io, """<circle cx="$(num(X(u[1])))" cy="$(num(Y(u[2])))" r="2"/>""")
        println(io, """<text x="$(num(X(u[1] + 0.25)))" y="$(num(Y(u[2]) + 3))" font-size="10" $LETRA>$texto</text>""")
    end
    guardar_svg("helecho_caos.svg", ancho, alto, String(take!(io)))
end

figura_takagi()
figura_helecho()
