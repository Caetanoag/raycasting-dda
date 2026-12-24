--- Representa um vetor no espaço bidimensional.
---
--- Operações que retornam um vetor criam uma nova
--- instância, preservando os vetores de entrada.
--- O operador `==` compara as componentes exatamente;
--- `tostring` formata o vetor como `Vector2(x, y)`.
---
--- ### Exemplo
--- ```lua
--- local Vector2 = require("src.geometry.vector2")
--- local vector = Vector2:new(3, 4)
--- print(vector:length()) -- 5
--- ```
---@class Vector2
---@field x number Componente no eixo x.
---@field y number Componente no eixo y.
---@operator add(Vector2|number): Vector2
---@operator sub(Vector2|number): Vector2
---@operator mul(Vector2|number): Vector2
---@operator div(Vector2|number): Vector2
---@operator unm: Vector2
local Vector2 = {}
Vector2.__index = Vector2

--- Cria uma nova instância de Vector2.
---
--- Informe as duas componentes numéricas. Os valores
--- são armazenados sem conversão ou validação.
---
---@param x number Componente no eixo x.
---@param y number Componente no eixo y.
---@return Vector2 vector Nova instância.
function Vector2:new(x, y)
    return setmetatable({ x = x, y = y }, self)
end

--- Soma as componentes correspondentes de dois vetores.
---
--- Um escalar em qualquer lado de `+` é somado às
--- duas componentes do vetor.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a + Vector2:new(1, 2)) -- Vector2(4, 6)
--- print(2 + a) -- Vector2(5, 6)
--- ```
---@param a Vector2|number Operando esquerdo.
---@param b Vector2|number Operando direito.
---@return Vector2 sum Soma das componentes.
function Vector2.__add(a, b)
    if type(b) == "number" then
        return Vector2:new(a.x + b, a.y + b)
    elseif type(a) == "number" then
        return Vector2:new(a + b.x, a + b.y)
    end
    return Vector2:new(a.x + b.x, a.y + b.y)
end

--- Subtrai as componentes correspondentes de dois vetores.
---
--- A ordem dos operandos é preservada. Um escalar em
--- qualquer lado de `-` é usado nas duas componentes.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a - Vector2:new(1, 2)) -- Vector2(2, 2)
--- print(2 - a) -- Vector2(-1, -2)
--- ```
---@param a Vector2|number Operando esquerdo.
---@param b Vector2|number Operando direito.
---@return Vector2 difference Diferença entre as componentes.
function Vector2.__sub(a, b)
    if type(a) == "number" then
        return Vector2:new(a - b.x, a - b.y)
    elseif type(b) == "number" then
        return Vector2:new(a.x - b, a.y - b)
    end
    return Vector2:new(a.x - b.x, a.y - b.y)
end

--- Multiplica as componentes correspondentes de dois vetores.
---
--- Um escalar em qualquer lado de `*` escala as duas
--- componentes. Para o produto escalar entre vetores,
--- use `dot`.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a * Vector2:new(1, 2)) -- Vector2(3, 8)
--- print(2 * a) -- Vector2(6, 8)
--- ```
---@param a Vector2|number Operando esquerdo.
---@param b Vector2|number Operando direito.
---@return Vector2 product Produto das componentes.
function Vector2.__mul(a, b)
    if type(a) == "number" then
        return Vector2:new(a * b.x, a * b.y)
    elseif type(b) == "number" then
        return Vector2:new(a.x * b, a.y * b)
    end
    return Vector2:new(a.x * b.x, a.y * b.y)
end

--- Divide as componentes correspondentes de dois vetores.
---
--- A ordem dos operandos é preservada. Um escalar em
--- qualquer lado de `/` é usado nas duas componentes.
--- A divisão por zero segue as regras numéricas do Lua.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(6, 8)
--- print(a / Vector2:new(2, 4)) -- Vector2(3, 2)
--- print(24 / a) -- Vector2(4, 3)
--- ```
---@param a Vector2|number Dividendo.
---@param b Vector2|number Divisor.
---@return Vector2 quotient Quociente das componentes.
function Vector2.__div(a, b)
    if type(a) == "number" then
        return Vector2:new(a / b.x, a / b.y)
    elseif type(b) == "number" then
        return Vector2:new(a.x / b, a.y / b)
    end
    return Vector2:new(a.x / b.x, a.y / b.y)
end

--- Compara dois vetores por igualdade exata com `==`.
---
--- Retorna verdadeiro se `a.x == b.x` e `a.y == b.y`.
--- Para uma comparação com tolerância, use `almostEqual`.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a == Vector2:new(3, 4)) -- true
--- print(a == Vector2:new(3, 5)) -- false
--- ```
---@param a Vector2 Primeiro vetor.
---@param b Vector2 Segundo vetor.
---@return boolean equal Verdadeiro se as componentes são iguais.
function Vector2.__eq(a, b)
    return a.x == b.x and a.y == b.y
end

--- Inverte o sinal das duas componentes com `-` unário.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, -4)
--- print(-a) -- Vector2(-3, 4)
--- ```
---@param v Vector2 Vetor a ser negado.
---@return Vector2 opposite Vetor com sinais invertidos.
function Vector2.__unm(v)
    return Vector2:new(-v.x, -v.y)
end

--- Converte o vetor em texto com `tostring`.
---
--- Usa o formato `Vector2(x, y)`, com `%g` para
--- representar cada componente.
---
--- ### Exemplo
--- ```lua
--- print(tostring(Vector2:new(3, 4.5))) -- Vector2(3, 4.5)
--- ```
---@param v Vector2 Vetor a ser formatado.
---@return string text Representação textual do vetor.
function Vector2.__tostring(v)
    return string.format(
        "Vector2(%g, %g)",
        v.x,
        v.y
    )
end

--- Verifica se dois vetores são aproximadamente iguais.
---
--- A diferença absoluta em cada componente deve
--- ser menor ou igual à tolerância `epsilon`.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(0, 0)
--- local b = Vector2:new(0.125, -0.125)
--- print(a:almostEqual(b)) -- false
--- print(a:almostEqual(b, 0.125)) -- true
--- ```
---@param other Vector2 Vetor a ser comparado.
---@param epsilon? number Tolerância absoluta por componente; padrão: `1e-6`.
---@return boolean equal Verdadeiro se ambas as diferenças estão dentro da tolerância.
function Vector2:almostEqual(other, epsilon)
    epsilon = epsilon or 1e-6
    return math.abs(self.x - other.x) <= epsilon
        and math.abs(self.y - other.y)
            <= epsilon
end

--- Cria uma cópia independente do vetor.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- local copy = a:clone()
--- copy.x = 10
--- print(a.x) -- 3
--- ```
---@return Vector2 copy Vetor com as mesmas componentes.
function Vector2:clone()
    return Vector2:new(self.x, self.y)
end

--- Calcula o comprimento do vetor pela fórmula √(x² + y²).
---
--- ### Exemplo
--- ```lua
--- print(Vector2:new(3, 4):length()) -- 5
--- ```
---@return number length Comprimento do vetor.
function Vector2:length()
    return math.sqrt(
        self.x * self.x + self.y * self.y
    )
end

--- Calcula o quadrado do comprimento do vetor.
---
--- Usa x² + y² para evitar o cálculo da raiz quadrada.
---
--- ### Exemplo
--- ```lua
--- print(Vector2:new(3, 4):lengthSquared()) -- 25
--- ```
---@return number lengthSquared Comprimento ao quadrado.
function Vector2:lengthSquared()
    return self.x * self.x + self.y * self.y
end

--- Calcula o produto vetorial em duas dimensões.
---
--- Retorna o determinante `self.x * other.y - self.y * other.x`,
--- que corresponde à componente z do produto vetorial em 3D.
--- Inverter a ordem dos vetores troca o sinal.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a:cross(Vector2:new(1, 2))) -- 2
--- ```
---@param other Vector2 Segundo vetor do produto.
---@return number determinant Componente z do produto vetorial.
function Vector2:cross(other)
    return self.x * other.y - self.y * other.x
end

--- Calcula o produto escalar entre dois vetores.
---
--- Soma os produtos das componentes correspondentes:
--- `self.x * other.x + self.y * other.y`.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a:dot(Vector2:new(1, 2))) -- 11
--- ```
---@param other Vector2 Segundo vetor do produto.
---@return number product Produto escalar.
function Vector2:dot(other)
    return self.x * other.x + self.y * other.y
end

--- Retorna um vetor unitário na mesma direção e sentido.
---
--- Divide cada componente pelo comprimento do vetor.
--- Gera um erro se o comprimento calculado for zero.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a:normalize()) -- Vector2(0.6, 0.8)
--- ```
---@return Vector2 unit Vetor normalizado.
function Vector2:normalize()
    local len = self:length()
    if len <= 0 then
        error("Impossivel normalizar o vetor", 2)
    end
    return self / len
end

--- Calcula a distância euclidiana até outro vetor.
---
--- A distância é o comprimento do vetor diferença.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(1, 2)
--- print(a:distance(Vector2:new(4, 6))) -- 5
--- ```
---@param other Vector2 Vetor de destino.
---@return number distance Distância entre os vetores.
function Vector2:distance(other)
    return (self - other):length()
end

--- Calcula o quadrado da distância euclidiana até outro vetor.
---
--- Soma os quadrados das diferenças entre as componentes,
--- evitando o cálculo da raiz quadrada.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(1, 2)
--- print(a:distanceSquared(Vector2:new(4, 6))) -- 25
--- ```
---@param other Vector2 Vetor de destino.
---@return number distanceSquared Distância ao quadrado.
function Vector2:distanceSquared(other)
    return (self - other):lengthSquared()
end

--- Rotaciona o vetor em torno da origem.
---
--- Em coordenadas cartesianas com y para cima, ângulos
--- positivos giram no sentido anti-horário.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(1, 0)
--- local rotated = a:rotate(math.pi / 2)
--- print(rotated:almostEqual(Vector2:new(0, 1))) -- true
--- ```
---@param angle number Ângulo de rotação em radianos.
---@return Vector2 rotated Vetor rotacionado.
function Vector2:rotate(angle)
    local c = math.cos(angle)
    local s = math.sin(angle)

    return Vector2:new(
        self.x * c - self.y * s,
        self.x * s + self.y * c
    )
end

--- Interpola linearmente entre este vetor e outro.
---
--- Usa `self + (other - self) * t`. Com `t = 0`, o
--- resultado tem as componentes de `self`; com `t = 1`,
--- as de `other`. Fora do intervalo [0, 1], extrapola.
---
--- ### Exemplo
--- ```lua
--- local a = Vector2:new(0, 0)
--- local b = Vector2:new(4, 8)
--- print(a:lerp(b, 0.5)) -- Vector2(2, 4)
--- print(a:lerp(b, 1.5)) -- Vector2(6, 12)
--- ```
---@param other Vector2 Vetor de destino.
---@param t number Fator de interpolação.
---@return Vector2 result Vetor interpolado ou extrapolado.
function Vector2:lerp(other, t)
    return self + (other - self) * t
end

return Vector2
