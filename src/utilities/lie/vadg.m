function vad = vadg(g, vg)%#codegen
%% VADG Variation of ADG
%
% This function calculates v(Ad(g)) = Ad(g)*ad(v).
%
% VAD = VADG(G, VG) calculates the variation VAD of the adjoijnt of the
% homogeneous transformation ADG(G) given variation VG.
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

% VADG(G, VG)
narginchk(2, 2);

% VADG(___)
nargoutchk(0, 1);



%% Algorithm

vad = pagemult(adg(g), ady(vg));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
