function decorateImpl(~, ax)
%% DECORATEIMPL



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% DECORATEIMPL(OBJ, AX)
narginchk(2, 2);

% DECORATEIMPL(___)
nargoutchk(0, 0);



%% Algorithm

viz.beautify(ax);
pbaspect(ax, [ 1 , 1 , 1 ]);
daspect(ax, [ 1 , 1 , 1 ]);
view(ax, [ 40 , 10 ]);
rotate3d(ax, 'on');


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
