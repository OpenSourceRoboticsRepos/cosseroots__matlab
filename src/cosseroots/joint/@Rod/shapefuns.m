function b = shapefuns(obj, s)%#codegen
%% SHAPEFUNS Evaluate the rod's shape function at a given path coordinate
%
% B = SHAPEFUNS(ROD, S) evaluates the rod ROD's basis function at path
% coordinate S.
%
% Inputs:
%
%   ROD                     Rod object.
% 
%   S                       1xK array of path coordinates at which to evaluate
%                           basis/shape functions.
%
% Outputs:
%
%   B                       NxMxK array of evaluated shape functions where N is
%                           the number of parametrized strains, M is the number
%                           of degrees of freedom associated with the rod's
%                           generalized coordinates, and K is the number of
%                           knots.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release in V2



%% Parse arguments

% SHAPEFUNS(ROD)
% SHAPEFUNS(ROD, S)
narginchk(1, 2);

% SHAPEFUNS(___)
% B = SHAPEFUNS(___)
nargoutchk(0, 1);

% SHAPEFUNS(ROD)
if nargin < 2 || isempty(s)
  s = [];
end



%% Algorithm

% If no path abscissae given, we will use the matrix pre-evaluated at spectral
% node values
if isempty(s)
  b = obj.ShapeFunctionSpectral;

% Evaluate at user-defined values
else
  % Number of parametrized strains
  ns = obj.StrainNumber;
  
  b = obj.ShapeFunctionVectorToMatrix .* repmat(permute(evaluate(obj.BasisFunction, s, [0, 1]), [3, 1, 2]), ns, ns, 1);

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
