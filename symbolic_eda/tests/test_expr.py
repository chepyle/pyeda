import unittest
import sympy
from symbolic_eda.expr import exprvar, Expression

class TestExpression(unittest.TestCase):

    def test_exprvar(self):
        a = exprvar('a')
        b = exprvar('b')
        self.assertNotEqual(a, b)
        self.assertEqual(a, exprvar('a'))

    def test_and(self):
        a = exprvar('a')
        b = exprvar('b')
        c = a & b
        self.assertEqual(str(c), "a & b")

    def test_or(self):
        a = exprvar('a')
        b = exprvar('b')
        c = a | b
        self.assertEqual(str(c), "a | b")

    def test_invert(self):
        a = exprvar('a')
        b = ~a
        self.assertEqual(str(b), "~a")

    def test_satisfy_one_sat(self):
        a = exprvar('a')
        b = exprvar('b')
        f = a & ~b
        sol = f.satisfy_one()
        self.assertIsNotNone(sol)
        self.assertTrue(sol['a'])
        self.assertFalse(sol['b'])

    def test_satisfy_one_unsat(self):
        a = exprvar('a')
        f = a & ~a
        sol = f.satisfy_one()
        self.assertIsNone(sol)

    def test_true_false(self):
        a = exprvar('a')
        b = exprvar('b')
        f_true = Expression(sympy.true)
        f_false = Expression(sympy.false)

        self.assertIsNotNone(f_true.satisfy_one())
        self.assertIsNone(f_false.satisfy_one())

if __name__ == '__main__':
    unittest.main()
