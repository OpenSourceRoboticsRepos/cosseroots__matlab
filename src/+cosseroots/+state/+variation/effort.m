function x = effort(f, qa)
%% EFFORT
%
% X = EFFORT(F)
%
% X = EFFORT(F, QA)
%
% Inputs:
%
%   F                       6xN array of generalized forces.
% 
%   QA                      KxN array of generalized joint forces.
%
% Outputs:
%
%   X                       Structure with fields
%                             F  	6xN
%                             Q   KxN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Initial release



%% Initialization

persistent indF indQ

if isempty(indF)
  indF = 0 + [1,2,3,4,5,6];
  indQ = indF + 1;
end



%% Parse arguments

% EFFORT(F)
% EFFORT(F, QA)
narginchk(1, 2);

% EFFORT(___)
% X = EFFORT(___)
nargoutchk(0, 1);

% Ensure F is a column vector
if isvector(f)
  f = f(:);
end

% EFFORT(Y)
if nargin == 1 && nx > 6
  x = cosseroots.state.variation.effort(f(indF,:), f(indQ:end,:));
  return;
end

% EFFORT(F)
if nargin < 2 || isempty(qa)
  qa = zeros(0, nf);
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.variation.effort' ...
  , 'f', f ...
  , 'qa', qa ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
