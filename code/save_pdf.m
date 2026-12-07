function save_pdf(fig, file)
%SAVE_PDF Saves a figure as a vector PDF.
if exist('exportgraphics', 'file') || exist('exportgraphics', 'builtin')
    exportgraphics(fig, file, 'ContentType', 'vector');   % MATLAB R2020a or later
else
    print(fig, file, '-dpdf');
end
end
