import jax.numpy as jnp

class Expression:
    """Boolean function represented by a JAX array."""

    def __init__(self, value):
        if not isinstance(value, jnp.ndarray):
            raise TypeError("Expression value must be a JAX array.")
        self.value = value

    def __repr__(self):
        return f"Expression({self.value})"

    def __and__(self, other):
        if not isinstance(other, Expression):
            raise TypeError("Both operands must be Expression instances.")
        return Expression(jnp.bitwise_and(self.value, other.value))

    def __or__(self, other):
        if not isinstance(other, Expression):
            raise TypeError("Both operands must be Expression instances.")
        return Expression(jnp.bitwise_or(self.value, other.value))

    def __invert__(self):
        return Expression(1 - self.value)
