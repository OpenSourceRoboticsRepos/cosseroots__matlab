function [vxi, vxidot, vxiddot] = strain(rod, s, xe, vxe)
%% STRAIN Calculate the variation of strains
%
% STRAIN(ROD, S, XE, VXE) evaluate the variation of strain XI given the rod ROD,
% elastic coordinates structure XE, and variation of elastic coordinates VXE.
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
%   VXE                     Joint state variation structure with fields
%                             q       ExV
%                             qdot    ExV
%                             qddot   ExV
%
% Outputs:
%
%   VXI                     6xV array of variation of generalized strains.
% 
%   VXIDOT                  6xV array of variation of generalized strain
%                           velocities.
% 
%   VXIDDOT                 6xV array of variation of generalized strain
%                           accelerations.ss



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-07-27
%       * Initial release



%% Parse arguments

% STRAIN(ROD, S, XE, VXE)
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
    vxi = pagemult(BPhi, vj2q(vxe));
 vxidot = pagemult(BPhi, vj2qdot(vxe));
vxiddot = pagemult(BPhi, vj2qddot(vxe));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
