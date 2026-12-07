function write_lines(file, lines)
%WRITE_LINES Writes a cell array of strings to a text file and to the screen.
fid = fopen(file, 'w');
for i = 1:numel(lines)
    fprintf(fid, '%s\n', lines{i});
    fprintf('%s\n', lines{i});
end
fclose(fid);
end
