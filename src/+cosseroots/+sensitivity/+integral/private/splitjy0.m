function [jQ, jr, jeta, jetadot, jl, jqa] = splitjy0(jy)
%% SPLITJY0 Split solution Jacobian into its componenents
%
% [JQ, JR, JETA, JETADOT, JL, JQA] = SPLITJY0(JY)
%
% Inputs:
%
%   JY                      Description of argument JY
%
% Outputs:
%
%   JQ                      Description of argument JQ
% 
%   JR                      Description of argument JR
% 
%   JETA                    Description of argument JETA
% 
%   JETADOT                 Description of argument JETADOT
% 
%   JL                      Description of argument JL
% 
%   JQA                     Description of argument JQA



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-10
%       * Initial release



%% Parse arguments

% SPLITJY0(JY)
narginchk(1, 1);

% [JQ, JR, JETA, JETADOT] = SPLITJY0(JY)
% [JQ, JR, JETA, JETADOT, JL] = SPLITJY0(JY)
% [JQ, JR, JETA, JETADOT, JL, JQA] = SPLITJY0(JY)
nargoutchk(4, 6);



%% Algorithm

persistent cQ cr ceta cetadot cl cqa

% Initialize persistent variables
if isempty(cQ)
  % Indices of where different partial Jacobians can be found in the Jacobian
  % state YJ
  cQ      = 0            + [1,2,3,4];
  cr      = cQ(end)      + [1,2,3];
  ceta    = cr(end)      + [1,2,3,4,5,6];
  cetadot = ceta(end)    + [1,2,3,4,5,6];
  cl      = cetadot(end) + [1,2,3,4,5,6];
  cqa     = cl(end)      + 1;
  
end

% Known and fixed pieces of solution Jacobian
jQ      = jy(:,cQ);
jr      = jy(:,cr);
jeta    = jy(:,ceta);
jetadot = jy(:,cetadot);

% [JQ, JR, JETA, JETADOT, JL] = SPLITJY0(JY)
% [JQ, JR, JETA, JETADOT, JL, JQA] = SPLITJY0(JY)
if nargout > 4
  jl = jy(:,cl);
  
end

% [JQ, JR, JETA, JETADOT, JL, JQA] = SPLITJY0(JY)
if nargout > 5
  jqa = jy(:,cqa:end);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
