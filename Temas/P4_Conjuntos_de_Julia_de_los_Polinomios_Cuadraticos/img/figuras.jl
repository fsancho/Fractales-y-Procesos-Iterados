#=
figuras.jl — las figuras de «Conjuntos de Julia de los polinomios cuadráticos» que se generan en Julia (en vez de con
TikZ: la galería eran nubes de miles de puntos, demasiado grandes para convertirlas a SVG en el navegador).

    julia Temas/P4_Conjuntos_de_Julia_de_los_Polinomios_Cuadraticos/img/figuras.jl

Escribe, en esta carpeta:
  · galeria-a.svg … galeria-h.svg   Los ocho conjuntos de Julia de f_c(z) = z² + c de la galería (figura «fig-galeria»),
                                    con los parámetros de la figura 14.7 de Falconer (salvo (h): c = i en vez de −i),
                                    cada uno con su rótulo «(a) c = …».
Sin paquetes: solo Julia.

El método, el mismo para los ocho: la ESTIMACIÓN DE LA DISTANCIA a 𝒥(f_c). Si la órbita de z escapa, con zₙ = f_cⁿ(z) y
zₙ' = (f_cⁿ)'(z) = 2zₙ₋₁·zₙ₋₁' (z₀' = 1), la distancia de z a 𝒥 es, salvo un factor acotado, |zₙ| log|zₙ| / |zₙ'|. Se
marca cada píxel cuya distancia estimada es menor que su tamaño: sale la frontera de K(f_c), sea una curva (a–f), un
polvo (g, donde todo escapa) o una dendrita (h, donde K = 𝒥 no tiene interior). Los puntos que no escapan son del
interior de K y no se marcan.
=#

const LETRA = "font-family=\"'Latin Modern Roman','CMU Serif','Times New Roman',serif\""
num(x) = string(round(x; digits = 3))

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
    distancia_julia(z, c; iteraciones = 600, radio = 1e4) -> Float64

La distancia estimada de `z` al conjunto de Julia de `f_c(z) = z² + c` (`Inf` si la órbita no escapa: `z` está en el
interior de K(f_c), o tan cerca de 𝒥 que no escapa en `iteraciones` pasos).
"""
function distancia_julia(z, c; iteraciones = 600, radio = 1e4)
    dz = one(z)
    for _ in 1:iteraciones
        abs2(z) > radio^2 && return abs(z) * log(abs(z)) / abs(dz)
        dz = 2z * dz
        z = z^2 + c
    end
    return Inf
end

"""
    marcar_frontera(c, xs, ys, h) -> BitMatrix

Los píxeles (filas de arriba abajo) cuyo centro está a menos de `h` de 𝒥(f_c) (según la estimación).
"""
marcar_frontera(c, xs, ys, h) = BitMatrix([distancia_julia(complex(x, y), c) < h for y in reverse(ys), x in xs])

"El trazado SVG de los píxeles marcados, por tramos horizontales (en unidades de píxel)."
function tramos(m::BitMatrix)
    io = IOBuffer()
    for f in axes(m, 1)
        j = 1
        while j <= size(m, 2)
            if m[f, j]
                k = j
                while k < size(m, 2) && m[f, k + 1]; k += 1; end
                print(io, "M", j - 1, " ", f - 1, "h", k - j + 1, "v1h-", k - j + 1, "z")
                j = k + 1
            else
                j += 1
            end
        end
    end
    return String(take!(io))
end

"El número con coma decimal y el signo menos tipográfico («−0,1»)."
decimal(x) = replace(replace(string(isinteger(x) ? Int(x) : x), "." => ","), "-" => "−")
"El rótulo de c = a + bi, con c e i en cursiva."
function rotulo(letra, c)
    a, b = real(c), imag(c)
    partes = String[]
    a != 0 && push!(partes, decimal(a))
    if b != 0
        coef = abs(b) == 1 ? "" : decimal(abs(b))
        signo = b < 0 ? (isempty(partes) ? "−" : " − ") : (isempty(partes) ? "" : " + ")
        push!(partes, signo * coef * "<tspan font-style=\"italic\">i</tspan>")
    end
    return "($letra) <tspan font-style=\"italic\">c</tspan> = " * join(partes)
end

const GALERIA = [('a', complex(-0.1, 0.1)), ('b', complex(-0.5, 0.5)), ('c', complex(-1.0, 0.05)),
                 ('d', complex(-0.2, 0.75)), ('e', complex(0.25, 0.52)), ('f', complex(-0.5, 0.55)),
                 ('g', complex(0.0, 0.66)), ('h', complex(0.0, 1.0))]

function figura_galeria()
    xmin, xmax, ymin, ymax = -1.75, 1.75, -1.25, 1.25    # (la misma ventana para los ocho: se comparan a la vista)
    n = 440                                               # (píxeles de ancho)
    h = (xmax - xmin) / n
    xs = range(xmin + h / 2, xmax - h / 2; length = n)
    ys = range(ymin + h / 2, ymax - h / 2; length = round(Int, (ymax - ymin) / h))
    ancho = 200.0                                         # (puntos)
    s = ancho / n
    alto_dibujo = length(ys) * s
    for (letra, c) in GALERIA
        m = marcar_frontera(c, xs, ys, h)
        contenido = """<path transform="scale($(num(s)))" fill="black" shape-rendering="crispEdges" d="$(tramos(m))"/>
        <text x="$(num(ancho / 2))" y="$(num(alto_dibujo + 13))" text-anchor="middle" font-size="10" $LETRA>$(rotulo(letra, c))</text>"""
        guardar_svg("galeria-$letra.svg", ancho, alto_dibujo + 17, contenido)
    end
end

println("Figuras de «Conjuntos de Julia de los polinomios cuadráticos»:")
figura_galeria()
