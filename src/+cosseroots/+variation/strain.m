function [vxi, vxidot, vxiddot] = strain(rod, s, xe, xve)
%% STRAIN Calculate the variation of strains
%
% STRAIN(ROD, S, XE, XVE) evaluate the variation of strain XI given the rod ROD,
% elastic coordinates structure XE, and variation of elastic coordinates XVE.
% 
% Inputs:
%
%   ROD                     Rod object.
% 
%   S                       1xN array of path coordinates in [ 0.0 , 1.0 ] on
%                           which to evaluate the variation of strains
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   XVE                     Joint state variation structure with fields
%                             q       ExE
%                             qdot    ExE
%                             qddot   ExE
%
% Outputs:
%
%   VXI                     6x(6+E) array of variation of generalized strains.
% 
%   VXIDOT                  6x(6+E) array of variation of generalized strain
%                           velocities.
% 
%   VXIDDOT                 6x(6+E) array of variation of generalized strain
%                           accelerations.ss



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-27
% Changelog:
%   2022-07-27
%       * Initial release



%% Parse arguments

% STRAIN(ROD, S, XE, XVE)
narginchk(4, 4)

% STRAIN(___)
% VXI = STRAIN(___)
% [VXI, VXIDOT] = STRAIN(___)
% [VXI, VXIDOT, VXIDDOT] = STRAIN(___)
nargoutchk(0, 3);



%% Algorithm

% Build state of variation of deformation coordinates
% 6 x V x 1
BPhi    = pagemult(rod.B, cosseroots.basis(rod, s));
vxi     = zeros(6, 6 + rod.NQe, numel(s));
vxidot  = vxi;
vxiddot = vxi;
    vxi(:,7:end,:) = pagemult(BPhi, xve.q);
 vxidot(:,7:end,:) = pagemult(BPhi, xve.qdot);
vxiddot(:,7:end,:) = pagemult(BPhi, xve.qddot);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
