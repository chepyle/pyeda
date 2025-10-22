import unittest
import jax.numpy as jnp
from jaxeda.expr import Expression

class TestExpression(unittest.TestCase):

    def test_init(self):
        val = jnp.array([0, 1, 0, 1])
        expr = Expression(val)
        self.assertTrue(jnp.array_equal(expr.value, val))

    def test_and(self):
        a = Expression(jnp.array([0, 0, 1, 1]))
        b = Expression(jnp.array([0, 1, 0, 1]))
        c = a & b
        self.assertTrue(jnp.array_equal(c.value, jnp.array([0, 0, 0, 1])))

    def test_or(self):
        a = Expression(jnp.array([0, 0, 1, 1]))
        b = Expression(jnp.array([0, 1, 0, 1]))
        c = a | b
        self.assertTrue(jnp.array_equal(c.value, jnp.array([0, 1, 1, 1])))

    def test_invert(self):
        a = Expression(jnp.array([0, 1]))
        b = ~a
        self.assertTrue(jnp.array_equal(b.value, jnp.array([1, 0])))

if __name__ == '__main__':
    unittest.main()
