local Rectangle =
    require("src.geometry.rectangle")

--- Representa um círculo no espaço bidimensional.
---
--- Todas as operações de transformação retornam uma
--- nova instância, preservando o círculo original.
---
--- ### Exemplo
--- ```lua
--- local Circle = require("src.geometry.circle")
--- local Vector2 = require("src.geometry.vector2")
---
--- local circle = Circle:new(5, Vector2:new(0, 0))
--- print(circle:area())
--- ```
---@class Circle
---@field radius number Raio positivo do círculo.
---@field center Vector2 Centro em coordenadas cartesianas.
---@operator mul(number): Circle
---@operator div(number): Circle
local Circle = {}
Circle.__index = Circle

--- Cria uma nova instância de Circle.
---
--- O raio deve ser estritamente maior que zero.
--- O vetor de centro é clonado para evitar o
--- compartilhamento involuntário de referências.
---
---@param radius number Raio positivo do círculo.
---@param center Vector2 Centro do círculo.
---@return Circle circle Nova instância.
function Circle:new(radius, center)
    assert(
        radius > 0,
        "O raio deve ser maior que 0"
    )
    return setmetatable({
        radius = radius,
        center = center:clone(),
    }, self)
end

--- Calcula a área do círculo pela fórmula πr².
---@return number area Área em unidades quadradas.
function Circle:area()
    return math.pi * self.radius * self.radius
end

--- Calcula o perímetro do círculo pela fórmula 2πr.
---@return number perimeter Comprimento da circunferência.
function Circle:perimeter()
    return 2 * math.pi * self.radius
end

--- Calcula o diâmetro do círculo pela fórmula 2r.
---@return number diameter Diâmetro do círculo.
function Circle:diameter()
    return 2 * self.radius
end

--- Retorna o menor retângulo alinhado aos eixos
--- cartesianos que contém completamente o círculo.
---
--- O retângulo possui o mesmo centro do círculo,
--- com largura e altura iguais ao seu diâmetro.
---
--- ### Exemplo
--- ```lua
--- local circle = Circle:new(5, Vector2:new(0, 0))
--- local box = circle:boundingBox()
---
--- print(box.width)  -- 10
--- print(box.height) -- 10
--- ```
---@return Rectangle box Retângulo delimitador (AABB).
function Circle:boundingBox()
    return Rectangle.fromCenter(
        self.center,
        self.radius * 2,
        self.radius * 2
    )
end

--- Cria uma cópia independente do círculo.
---
--- O raio e as coordenadas do centro são preservados,
--- mas as instâncias não compartilham o mesmo vetor.
---
--- ### Exemplo
--- ```lua
--- local copy = circle:clone()
--- copy.center.x = 100
---
--- -- O centro do círculo original não é alterado.
--- ```
---@return Circle circle Cópia independente.
function Circle:clone()
    return Circle:new(self.radius, self.center)
end

--- Verifica se um ponto pertence ao círculo.
---
--- A comparação utiliza a distância ao quadrado,
--- evitando o cálculo desnecessário da raiz quadrada.
---
--- Condição: d² ≤ r².
---
--- Pontos sobre a circunferência também são considerados
--- pertencentes ao círculo.
---
--- ### Exemplo
--- ```lua
--- local circle = Circle:new(5, Vector2:new(0, 0))
---
--- circle:contains(Vector2:new(3, 0)) -- true
--- circle:contains(Vector2:new(5, 0)) -- true
--- circle:contains(Vector2:new(6, 0)) -- false
--- ```
---@param point Vector2 Ponto a ser verificado.
---@return boolean contains Verdadeiro se o ponto pertence ao círculo.
function Circle:contains(point)
    return point:distanceSquared(self.center)
        <= self.radius * self.radius
end

--- Verifica se dois círculos possuem pontos em comum.
---
--- Existe interseção quando a distância entre os centros
--- é menor ou igual à soma dos raios.
---
--- Condição: d ≤ r₁ + r₂.
---
--- Círculos tangentes também são considerados em interseção.
---
--- ### Exemplo
--- ```lua
--- local a = Circle:new(5, Vector2:new(0, 0))
--- local b = Circle:new(5, Vector2:new(10, 0))
--- local c = Circle:new(5, Vector2:new(11, 0))
---
--- a:intersects(b) -- true
--- a:intersects(c) -- false
--- ```
---@param other Circle Círculo a ser comparado.
---@return boolean intersects Verdadeiro se existe interseção.
function Circle:intersects(other)
    return self.center:distance(other.center)
        <= other.radius + self.radius
end

--- Translada o círculo por um vetor de deslocamento.
---
--- O raio é preservado e o centro é deslocado pela
--- adição vetorial: C' = C + v.
---
--- Esta operação não modifica o círculo original.
---
--- ### Exemplo
--- ```lua
--- local a = Circle:new(5, Vector2:new(10, 20))
--- local b = a:translate(Vector2:new(3, -5))
---
--- print(b.center.x) -- 13
--- print(b.center.y) -- 15
--- print(b.radius)   -- 5
--- ```
---@param vector2 Vector2 Vetor de deslocamento.
---@return Circle circle Círculo transladado.
function Circle:translate(vector2)
    return Circle:new(
        self.radius,
        self.center + vector2
    )
end

--- Compara dois círculos por igualdade geométrica exata.
---
--- Dois círculos são iguais quando possuem o mesmo raio
--- e as mesmas coordenadas de centro.
---
--- Não utiliza tolerância numérica para o raio.
---
---@param a Circle Primeiro círculo.
---@param b Circle Segundo círculo.
---@return boolean equal Resultado da comparação.
function Circle.__eq(a, b)
    return a.center == b.center
        and a.radius == b.radius
end

--- Escala o raio do círculo por um fator multiplicativo.
---
--- O centro permanece inalterado.
--- O fator de escala deve ser positivo.
---
--- A operação aceita o escalar em ambos os lados
--- e não modifica o círculo original.
---
--- ### Exemplo
--- ```lua
--- local a = Circle:new(5, Vector2:new(0, 0))
---
--- local b = a * 2   -- Raio 10
--- local c = 2 * a   -- Raio 10
--- local d = a * 0.5 -- Raio 2.5
--- ```
---@param a Circle|number Operando esquerdo.
---@param b Circle|number Operando direito.
---@return Circle|nil result Círculo escalado.
function Circle.__mul(a, b)
    assert(
        type(a) == "number" or type(b) == "number",
        "Só é possível multiplicar um circulo por um número (operação de escala)"
    )
    if type(a) == "number" then
        return Circle:new(b.radius * a, b.center)
    elseif type(b) == "number" then
        return Circle:new(b * a.radius, a.center)
    end
end

--- Escala o raio do círculo por um fator divisivo.
---
--- O divisor deve ser estritamente maior que zero.
--- O centro permanece inalterado.
---
--- Esta operação não modifica o círculo original.
--- A divisão de um número por um círculo não é suportada.
---
--- ### Exemplo
--- ```lua
--- local a = Circle:new(10, Vector2:new(0, 0))
---
--- local b = a / 2   -- Raio 5
--- local c = a / 0.5 -- Raio 20
--- ```
---@param a Circle Círculo a ser escalado.
---@param b number Divisor positivo.
---@return Circle result Círculo escalado.
function Circle.__div(a, b)
    assert(
        type(b) == "number" and b > 0,
        "O divisor deve ser um número positivo"
    )

    return Circle:new(a.radius / b, a.center)
end

--- Retorna uma representação textual do círculo.
---
--- Formato: C(x, y), R(r).
---
--- Utilizado principalmente para depuração e registro
--- de informações geométricas.
---
--- ### Exemplo
--- ```lua
--- local circle = Circle:new(5, Vector2:new(10, 20))
--- print(circle) -- C(10, 20), R(5)
--- ```
---@param c Circle Círculo a ser formatado.
---@return string representation Representação textual.
function Circle.__tostring(c)
    return string.format(
        "C(%g, %g), R(%g)",
        c.center.x,
        c.center.y,
        c.radius
    )
end

return Circle
