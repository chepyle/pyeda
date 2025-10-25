import sympy
import z3
from sympy.logic.boolalg import And, Or, Not, BooleanTrue, BooleanFalse
from sympy import Symbol

_VARS = {}

def exprvar(name):
    """Return a unique Expression variable."""
    if name in _VARS:
        return _VARS[name]

    var = Expression(sympy.symbols(name))
    _VARS[name] = var
    return var

class Expression:
    """Boolean function represented by a SymPy expression."""

    def __init__(self, expr):
        if not isinstance(expr, sympy.Basic):
            raise TypeError("Expression value must be a SymPy object.")
        self.expr = expr

    def __repr__(self):
        return str(self.expr)

    def __and__(self, other):
        if not isinstance(other, Expression):
            raise TypeError("Operand must be an Expression instance.")
        return Expression(And(self.expr, other.expr).simplify())

    def __or__(self, other):
        if not isinstance(other, Expression):
            raise TypeError("Operand must be an Expression instance.")
        return Expression(Or(self.expr, other.expr).simplify())

    def __invert__(self):
        return Expression(Not(self.expr).simplify())

    def satisfy_one(self):
        """Find a satisfying assignment for the expression."""
        solver = z3.Solver()
        z3_expr = _sympy_to_z3(self.expr)
        solver.add(z3_expr)

        if solver.check() == z3.sat:
            model = solver.model()
            return {str(d): model[d] for d in model.decls()}
        return None

def _sympy_to_z3(expr):
    """Translate a SymPy boolean expression to a Z3 expression."""
    if isinstance(expr, BooleanTrue):
        return z3.BoolVal(True)

    if isinstance(expr, BooleanFalse):
        return z3.BoolVal(False)

    if isinstance(expr, Symbol):
        return z3.Bool(str(expr))

    if isinstance(expr, And):
        return z3.And(*[_sympy_to_z3(arg) for arg in expr.args])

    if isinstance(expr, Or):
        return z3.Or(*[_sympy_to_z3(arg) for arg in expr.args])

    if isinstance(expr, Not):
        return z3.Not(_sympy_to_z3(expr.args[0]))

    raise TypeError(f"Unsupported expression type: {type(expr)}")
