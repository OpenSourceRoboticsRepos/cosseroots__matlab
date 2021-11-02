function Kee = generalized_stiffness(rod)
%% GENERALIZED_STIFFNESS 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
% Outputs:
%
%   KEE                 Description of argument KEE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-29
% Changelog:
%   2021-10-29
%       * Initial release



%% Do your code magic here



nq = rod.NQ;

% K = rod.L * integral(@(s) transpose(bss(rod, s)) * rod.Ha * bss(rod, s), 0, 1, 'ArrayValued', true);

Kee_1 = integral(@(s) ode_rhs(rod, s, []), 0, 1, 'ArrayValued', true);

[~, Kee_2] = ode45(@(s, y) ode_rhs(rod, s, []), [0, 1], zeros(nq*nq, 1));
Kee_2 = permute(Kee_2(end,:), [2, 1]);


Kee_1 = reshape(Kee_1, nq, nq);
Kee_2 = reshape(Kee_2, nq, nq);

Kee = Kee_1;


end


function dkdx = ode_rhs(rod, s, x)
%% ODE_RHS



phi = rod.Basis(rod, s);

dkdx = rod.L * transpose(phi) * rod.Ha * phi;

dkdx = dkdx(:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
