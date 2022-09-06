function xout = makestate(tp, xin)
%% MAKESTATE Make a state of a certain type
%
% X = MAKESTATE(TP) makes default state X of type TP.
%
% X = MAKESTATE(TP, XIN) uses values in XIN to pre-populate the state X.
%
% Inputs:
%
%   TP                      String representing the type of state to create
%
%   XIN                     NxM array of values to pre-populate X with.
%
% Outputs:
%
%   X                       State vector/array.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-06
% Changelog:
%   2022-09-06
%       * Initial release



%% Parse arguments

% MAKESTATE(TP, XIN)
narginchk(1, 2);

% MAKESTATE(___)
% X = MAKESTATE(___)
nargoutchk(0, 1);



%% Algorithm

% Lower-case the type
tp = char(lower(tp));

% Initialize state
xout = -1;

% Kinematic state
if isequal(tp, 'kinematics')
  % MAKESTATE('kinematics', K = [ G ])
  % MAKESTATE('kinematics', K = [ G ; ETA ])
  % MAKESTATE('kinematics', K = [ G ; ETA ; ETADOT ])
  if nargin < 2 || isempty(xin)
    xin = [ tformzero() ; twistzero() ; twistzero() ];
  end
  
  if isscalar(xin)
    xin = repmat([ tformzero() ; twistzero() ; twistzero() ], 1, xin);
  end
  
  xout = cat(1, xin, zeros(size(xin, 1) - 19, size(xin, 2)));
  
% Joint state
elseif isequal(tp,  'joint')
  % MAKESTATE('joint', K = [ Q ; QDOT ; QDDOT ])
  if narign < 2 || isempty(xin)
    xin = zeros(0, 1);
  end
  
  if isscalar(xin)
    xin = zeros(0, xin);
  end
  
  xout = xin;
  
  
% Deformation state
elseif isequal(tp, 'deformation')
  % MAKESTATE('deformation', K = [ E ])
  % MAKESTATE('deformation', K = [ E ; EDOT ])
  % MAKESTATE('deformation', K = [ E ; EDOT ; EDDOT ])
  if nargin < 2 || isempty(xin)
    xin = zeros(18, 1);
  end
  
  if isscalar(xin)
    xin = zeros(18, xin);
  end
  
  xout = cat(1, xin, zeros(size(xin, 1) - 18, size(xin, 2)));
  
  
% Effort state
elseif isequal(tp, 'effort')
  % MAKESTATE('effort', K = [ F ]);
  if nargin < 2 || isempty(xin)
    xin = zeros(6, 1);
  end
  
  if isscalar(xin)
    xin = zeros(6, xin);
  end
  
  xout = xin;

elseif isequal(tp, 'actuation')
  % MAKESTATE('actuation', K = [ QA ]);
  if nargin < 2 || isempty(xin)
    xin = zeros(0, 1);
  end
  
  if isscalar(xin)
    xin = zeros(0, xin);
  end
  
  xout = xin;

% Kinematic variation state
elseif isequal(tp, 'kinematicsvariation')
  % MAKESTATE('kinematicvariation', K = [ ZETA ])
  % MAKESTATE('kinematicvariation', K = [ ZETA ; ETA ])
  % MAKESTATE('kinematicvariation', K = [ ZETA ; ETA ; ETADOT ])
  if nargin < 2 || isempty(xin)
    xin = zeros(18, 1);
  end
  
  if isscalar(xin)
    xin = zeros(18, xin);
  end
  
  xout = cat(1, xin, zeros([ size(xin, 1) - 18 , size(xin, [ 2 , 3 ]) ]));

% Kinematic variation state
elseif isequal(tp, 'jointvariation')
  % MAKESTATE('jointvariation', K = [ VQ ; VQDOT ; VQDDOT ])
  if nargin < 2 || isempty(xin)
    xin = zeros(0, 1);
  end
  
  if isscalar(xin)
    xin = zeros(0, xin);
  end
  
  xout = xin;

% Kinematic variation state
elseif isequal(tp, 'deformationvariation')
  % MAKESTATE('deformationvariation', K = [ VE ])
  % MAKESTATE('deformationvariation', K = [ VE ; VEDOT ])
  % MAKESTATE('deformationvariation', K = [ VE ; VEDOT ; VEDDOT ])
  if nargin < 2 || isempty(xin)
    xin = zeros(18, 1);
  end
  
  if isscalar(xin)
    xin = zeros(18, xin);
  end
  
  xout = cat(1, xin, zeros([ size(xin, 1) - 18, size(xin, [ 2 , 3 ]) ]));

% Kinematic variation state
elseif isequal(tp, 'effortvariation')
  % MAKESTATE('effortvariation', K = [ VF ]);
  % MAKESTATE('effortvariation', K = [ VF ; VQA ]);
  if nargin < 2 || isempty(xin)
    xin = zeros(6, 1);
  end
  
  if isscalar(xin)
    xin = zeros(6, xin);
  end
  
  xout = xin;

% Kinematic variation state
elseif isequal(tp, 'actuationvariation')
  % MAKESTATE('effortvariation', K = [ VQA ]);
  if nargin < 2 || isempty(xin)
    xin = zeros(0, 1);
  end
  
  if isscalar(xin)
    xin = zeros(0, xin);
  end
  
  xout = xin;

end

% Default fallback if no result was defined
if numel(xout) == 1 && xout == -1
  throw(MException('ROBOTIC:UTILITIES:MAKESTATE:InvalidStateType', 'Invalid state type %s given.', tp));
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
