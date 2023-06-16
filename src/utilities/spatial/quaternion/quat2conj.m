function qa = quat2conj(q)%#codegen
%% QUAT2CONJ Calculate adjoint quaternion
%
% Inputs:
%
%   Q                   Description of argument Q
%
% Outputs:
%
%   QA                  Description of argument QA



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% QUAT2CONJ(Q);
narginchk(1, 1);

% QUAT2CONJ(Q);
% QP = QUAT2CONJ(Q);
nargoutchk(0, 1);



%% Algorithm

qa = cat(1, q(1,:), -q(2:4,:));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
