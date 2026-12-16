//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// A `try` clause requires its callee to be `throws`. Constructors and subscripts
// cannot spell `throws`, so `try` applied to a constructor call or a subscript
// call is always an error (E30091), just like `try` on a non-throwing function.
// Before the fix, the constructor case slipped through semantic checking into
// IR lowering (internal error), and the subscript case was silently ignored.

enum MyError
{
    Failed
}

struct S1
{
    int x;
    __init() { x = 1; }
}

int tryConstructor() throws MyError
{
    S1 s = try S1();
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'S1.init' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
    return s.x;
}

struct S2
{
    __subscript(int i) -> int { get { return i; } }
}

int trySubscript() throws MyError
{
    S2 s;
    return try s[0];
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'operator[]' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}
