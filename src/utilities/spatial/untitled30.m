T1 = tformrand(1);
T2 = tformrand(1);
g1 = tform2tpar(T1);
g2 = tform2tpar(T2);

assert(allisclose(tformmul(T1, T2)            , pagemult(T1, T2)));
assert(allisclose(tformdiv(T1, T2)            , T1 / T2));
assert(allisclose(pagemult(T1, tform2inv(T2)) , T1 / T2));

T1xT2 = tformmul(T1, T2);
T1dT2 = tformdiv(T1, T2);

assert(allisclose(tpar2tform(tpar2inv(g1)), tform2inv(T1)));

assert(allisclose(tpar2tform(tparmul(g1, g2))           , tformmul(T1, T2)));
assert(allisclose(tpar2tform(tparmul(g1, tpar2inv(g2))) , T1 / T2));
assert(allisclose(tpar2tform(tpardiv(g1, g2))           , T1 / T2));

cprintf('green', 'success\n');
