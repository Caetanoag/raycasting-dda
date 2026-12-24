local Vector2 = require("src.geometry.vector2")

--- Representa um retângulo alinhado aos eixos (AABB).
---
--- A posição indica as coordenadas mínimas em x e y.
--- A largura e a altura são estritamente positivas.
--- Translações e redimensionamentos retornam uma nova instância.
--- `==` compara a posição e as dimensões exatamente.
--- `tostring` formata o retângulo como `Rectangle(x, y, largura, altura)`.
---
--- ### Exemplo
--- ```lua
--- local Rectangle = require("src.geometry.rectangle")
--- local Vector2 = require("src.geometry.vector2")
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:area()) -- 24
--- ```
---@class Rectangle
---@field position Vector2 Vértice com as coordenadas mínimas.
---@field width number Largura positiva ao longo do eixo x.
---@field height number Altura positiva ao longo do eixo y.
---@operator add(Vector2|number): Rectangle
---@operator sub(Vector2|number): Rectangle
---@operator mul(number): Rectangle
local Rectangle = {}
Rectangle.__index = Rectangle

--- Cria uma nova instância de Rectangle.
---
--- Gera um erro se a largura ou a altura não for
--- estritamente positiva. Clona o vetor de posição
--- para que alterações nele não afetem o retângulo.
---
---@param position Vector2 Vértice com as coordenadas mínimas.
---@param width number Largura positiva do retângulo.
---@param height number Altura positiva do retângulo.
---@return Rectangle rect Nova instância.
function Rectangle:new(position, width, height)
    assert(width > 0, "Width deve ser positivo")
    assert(height > 0, "Height deve ser positivo")
    return setmetatable({
        position = position:clone(),
        width = width,
        height = height,
    }, self)
end

--- Calcula a área do retângulo multiplicando largura por altura.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- print(rect:area()) -- 24
--- ```
---@return number area Área em unidades quadradas.
function Rectangle:area()
    return self.width * self.height
end

--- Calcula o perímetro do retângulo pela fórmula 2 × (largura + altura).
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- print(rect:perimeter()) -- 20
--- ```
---@return number perimeter Comprimento do contorno.
function Rectangle:perimeter()
    return self.width * 2 + self.height * 2
end

--- Calcula o centro do retângulo.
---
--- Soma à posição metade da largura no eixo x e
--- metade da altura no eixo y.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:center()) -- Vector2(13, 22)
--- ```
---@return Vector2 center Centro em coordenadas cartesianas.
function Rectangle:center()
    return self.position
        + Vector2:new(
            self.width / 2,
            self.height / 2
        )
end

--- Verifica se um ponto está no interior do retângulo.
---
--- As coordenadas do ponto devem estar estritamente
--- entre os limites mínimo e máximo de cada eixo.
--- Pontos sobre as bordas ou os vértices ficam de fora.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- print(rect:contains(Vector2:new(3, 2))) -- true
--- print(rect:contains(Vector2:new(0, 2))) -- false
--- ```
---@param point Vector2 Ponto a ser verificado.
---@return boolean contains Verdadeiro se o ponto está no interior.
function Rectangle:contains(point)
    return point.x > self.position.x
        and point.x < self.position.x + self.width
        and point.y > self.position.y
        and point.y
            < self.position.y + self.height
end

--- Verifica se dois retângulos têm uma área em comum.
---
--- A interseção exige sobreposição de comprimento
--- positivo em ambos os eixos. O contato apenas por
--- uma borda ou por um vértice não conta.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- local overlapping = Rectangle:new(Vector2:new(5, 1), 2, 2)
--- local touching = Rectangle:new(Vector2:new(6, 1), 2, 2)
--- print(rect:intersects(overlapping)) -- true
--- print(rect:intersects(touching)) -- false
--- ```
---@param other Rectangle Retângulo a ser comparado.
---@return boolean intersects Verdadeiro se há sobreposição de área positiva.
function Rectangle:intersects(other)
    return self.position.x
            < other.position.x + other.width
        and self.position.x + self.width > other.position.x
        and self.position.y < other.position.y + other.height
        and self.position.y + self.height
            > other.position.y
end

--- Cria uma cópia independente do retângulo.
---
--- A cópia mantém as mesmas dimensões e ganha
--- seu próprio vetor de posição.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- local copy = rect:clone()
--- copy.position.x = 100
--- print(rect.position.x) -- 10
--- ```
---@return Rectangle copy Cópia independente.
function Rectangle:clone()
    return Rectangle:new(
        self.position,
        self.width,
        self.height
    )
end

--- Retorna as dimensões do retângulo em um novo vetor.
---
--- A componente x corresponde à largura e a y, à altura.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:size()) -- Vector2(6, 4)
--- ```
---@return Vector2 size Vetor com largura e altura.
function Rectangle:size()
    return Vector2:new(self.width, self.height)
end

--- Translada o retângulo sem alterar suas dimensões.
---
--- Soma o deslocamento à posição e retorna um novo
--- retângulo. Um número desloca os dois eixos pelo
--- mesmo valor.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:translate(Vector2:new(5, -2))) -- Rectangle(15, 18, 6, 4)
--- print(rect:translate(2)) -- Rectangle(12, 22, 6, 4)
--- ```
---@param vector2 Vector2|number Deslocamento por eixo ou escalar.
---@return Rectangle rect Retângulo transladado.
function Rectangle:translate(vector2)
    return Rectangle:new(
        self.position + vector2,
        self.width,
        self.height
    )
end

--- Cria um retângulo a partir do centro e das dimensões.
---
--- A posição é obtida subtraindo do centro metade da
--- largura em x e metade da altura em y. A largura
--- e a altura devem ser estritamente positivas.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle.fromCenter(Vector2:new(10, 20), 6, 4)
--- print(rect.position) -- Vector2(7, 18)
--- print(rect:center()) -- Vector2(10, 20)
--- ```
---@param center Vector2 Centro do retângulo.
---@param width number Largura positiva do retângulo.
---@param height number Altura positiva do retângulo.
---@return Rectangle rect Retângulo com o centro informado.
function Rectangle.fromCenter(
    center,
    width,
    height
)
    return Rectangle:new(
        Vector2:new(
            center.x - width / 2,
            center.y - height / 2
        ),
        width,
        height
    )
end

--- Compara dois retângulos por igualdade exata com `==`.
---
--- Retorna verdadeiro quando as coordenadas da posição,
--- a largura e a altura são iguais em ambos os retângulos.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect == Rectangle:new(Vector2:new(10, 20), 6, 4)) -- true
--- print(rect == Rectangle:new(Vector2:new(10, 20), 6, 5)) -- false
--- ```
---@param a Rectangle Primeiro retângulo.
---@param b Rectangle Segundo retângulo.
---@return boolean equal Verdadeiro se a posição e as dimensões são iguais.
function Rectangle.__eq(a, b)
    return a.width == b.width
        and a.position == b.position
        and a.height == b.height
end

--- Multiplica a largura e a altura do retângulo por um fator.
---
--- Use `retângulo * fator`, com o fator numérico à direita.
--- O fator deve ser estritamente positivo: zero gera dimensões inválidas.
--- O resultado é um novo retângulo com a mesma posição do vértice
--- de coordenadas mínimas. O retângulo original permanece inalterado.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- assert(rect * 2 == Rectangle:new(Vector2:new(10, 20), 12, 8))
--- assert(rect * 0.5 == Rectangle:new(Vector2:new(10, 20), 3, 2))
--- assert(rect.width == 6 and rect.height == 4)
--- ```
---@param rect Rectangle Retângulo a ser redimensionado.
---@param x number Fator de escala estritamente positivo.
---@return Rectangle newRectangle Novo retângulo com as dimensões ajustadas.
function Rectangle.__mul(rect, x)
    assert(
        type(x) == "number",
        "O fator deve ser um número"
    )
    assert(
        x >= 0,
        "O fator deve ser um número não negativo"
    )
    return Rectangle:new(
        rect.position,
        rect.width * x,
        rect.height * x
    )
end

--- Converte o retângulo em texto com `tostring`.
---
--- Usa o formato `Rectangle(x, y, largura, altura)`,
--- com `%g` para representar cada número.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(tostring(rect)) -- Rectangle(10, 20, 6, 4)
--- ```
---@param rect Rectangle Retângulo a ser formatado.
---@return string text Representação textual do retângulo.
function Rectangle.__tostring(rect)
    return string.format(
        "Rectangle(%g, %g, %g, %g)",
        rect.position.x,
        rect.position.y,
        rect.width,
        rect.height
    )
end

--- Translada o retângulo somando um deslocamento com `+`.
---
--- Equivale a `a:translate(b)`. A largura e a altura
--- são preservadas.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect + Vector2:new(5, -2)) -- Rectangle(15, 18, 6, 4)
--- ```
---@param a Rectangle Retângulo a ser transladado.
---@param b Vector2|number Deslocamento a ser somado.
---@return Rectangle rect Retângulo transladado.
function Rectangle.__add(a, b)
    return a:translate(b)
end

--- Translada o retângulo subtraindo um deslocamento com `-`.
---
--- Equivale a `a:translate(-b)`. A largura e a altura
--- são preservadas.
---
--- ### Exemplo
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect - Vector2:new(5, -2)) -- Rectangle(5, 22, 6, 4)
--- ```
---@param a Rectangle Retângulo a ser transladado.
---@param b Vector2|number Deslocamento a ser subtraído.
---@return Rectangle rect Retângulo transladado.
function Rectangle.__sub(a, b)
    return a:translate(-b)
end

return Rectangle
