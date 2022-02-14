function p = htp2trans(h)%#codegen
%% HTP2TRANS Extract translation from homogeneous transformation parameters
%
% P = HTP2TRANS(H) extracts translation vector P from homogeneous transformation
% matrix parameters H.
%
% Inputs:
%
%   H                       7xN array of homogeneous transformation matrices
%                           parameters composed of [ Q , P ], quaternions Q and
%                           translation P.
%
% Outputs:
%
%   P                       3xN array of translations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Initial release



%% Parse arguments

% HTP2TRANS(H)
narginchk(1, 1);

% HTP2TRANS(___)
% P = HTP2TRANS(___)
nargoutchk(0, 1);



%% Algorithm

% Simply extrat the 5th through 7th rows from the homogeneous transformation
% matrices' parametrization.
p = h([5,6,7],:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
