import jax.numpy as jnp
from jaxeda.expr import Expression

def main():
    """Demonstrates the JAX implementation of boolean expressions."""

    # Create two boolean expressions
    a = Expression(jnp.array([0, 0, 1, 1], dtype=jnp.uint8))
    b = Expression(jnp.array([0, 1, 0, 1], dtype=jnp.uint8))

    print(f"Expression A: {a.value}")
    print(f"Expression B: {b.value}")
    print("-" * 20)

    # Perform AND operation
    c_and = a & b
    print(f"A & B: {c_and.value}")

    # Perform OR operation
    c_or = a | b
    print(f"A | B: {c_or.value}")

    # Perform NOT operation
    c_not_a = ~a
    print(f"~A: {c_not_a.value}")

if __name__ == "__main__":
    main()
