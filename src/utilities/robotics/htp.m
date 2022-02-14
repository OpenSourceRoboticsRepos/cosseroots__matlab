function h = htp(Q, p)%#codegen
%% HTP Make a homogeneous transformation parameter
%
% H = HTP(Q, P)
%
% Inputs:
%
%   Q                       4xN array of quaternions.
% 
%   P                       3xN array of translations.
%
% Outputs:
%
%   H                       7xN array of homogeneous transformation parameters.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Initial release



%% Parse arguments

% HTP(Q, P)
narginchk(2, 2);

% HTP(___)
% H = HTP(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure both Q and P are column vectors
if isvector(Q)
  Q = Q(:);
end
if isvector(p)
  p = p(:);
end

h = [ Q ; p ];



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
