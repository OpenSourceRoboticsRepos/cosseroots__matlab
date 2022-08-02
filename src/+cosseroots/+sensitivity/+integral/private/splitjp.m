function [jqe, jqedot, jqeddot] = splitjp(jp, nqe)
%% SPLITJP Split solution Jacobian wrt Paramters into its componenents
%
% JQE = SPLITJP(JY, NQE)
%
% [JQE, JQEDOT] = SPLITJP(___)
%
% [JQE, JQEDOT, JQEDDOT] = SPLITJP(___)
%
% Inputs:
%
%   JP                      Description of argument JP
%
%   NQE                     Description of argument NQE
%
% Outputs:
%
%   JQE                     MxE array of ODE sensitivities with respect to
%                           elastic positions.
% 
%   JQEDOT                  MxE array of ODE sensitivities with respect to
%                           elastic velocities.
% 
%   JQEDDOT                 MxE array of ODE sensitivities with respect to
%                           elastic accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-10
%       * Initial release



%% Parse arguments

% SPLITJP(JP, NQE)
narginchk(2, 2);

% JQE = SPLITJP(JP)
% [JQE, JQEDOT] = SPLITJP(JP)
% [JQE, JQEDOT, JQEDDOT] = SPLITJP(JP)
nargoutchk(1, 3);



%% Algorithm

% Index vector of states
idxQe = 1:nqe;

% JQE = SPLITJP(JP)
jqe = jp(:,0 * nqe + idxQe,:);

% [JQE, JQEDOT] = SPLITJP(JP)
if nargout > 1
  jqedot = jp(:,1 * nqe + idxQe,:);
end

% [JQE, JQEDOT, JQEDDOT] = SPLITJP(JP)
if nargout > 2
  jqeddot = jp(:,2 * nqe + idxQe,:);
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

