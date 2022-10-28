function l = liebrkt(a, b)%#codegen
%% LIEBRKT Lie bracket operation
%
% Inputs:
%
%   A                       6xN vector.
% 
%   B                       6xN vector.
%
% Outputs:
%
%   L                       6xN vector Lie-bracket of A with B.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%   2022-03-01
%     * Update H1 documentation
%   2022-02-03
%     * Initial release



%% Parse arguments

% LIEBRKT(A, B)
narginchk(2, 2);

% LIEBRKT(___)
% L = LIEBRKT(___)
nargoutchk(0, 1);



%% Algorithm

ada = ady(a);
adb = ady(b);

l = adyinv(pagemult(ada, adb) - pagemult(adb, ada));



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
