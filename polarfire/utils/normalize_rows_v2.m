function P=normalize_rows_v2(C)
    P=C./sum(C,2);
end
