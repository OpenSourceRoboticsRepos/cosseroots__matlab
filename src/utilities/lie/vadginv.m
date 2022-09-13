function vadi = vadginv(g, vg)%#codegen
%% VADGINV Variation of ADGINV
%
% This function calculates v(Ad(inv(g))) = -ad(v)*Ad(inv(g))
%
% VADI = VADGINV(G, VG) calculates the variation VADI of the adjoint of the
% inverse homogeneous transformation ADGINV(G) given variation VG.
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations.
% 
%   VG                      6xN array of variations of the homogeneous
%                           transformations.
%
% Outputs:
%
%   VAD                     6x6xN array of variations of homogeneous
%                           transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-13
% Changelog:
%   2022-09-13
%       * Initial release



%% Parse arguments

% VADGINV(G, VG)
narginchk(2, 2);

% VADGINV(___)
nargoutchk(0, 1);



%% Algorithm

vadi = -pagemult(ady(vg), adginv(g));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
