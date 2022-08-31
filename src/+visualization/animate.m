function varargout = animate(mdl, t, q, varargin)
%% ANIMATE
%
% Inputs:
%
%   MDL                     Description of argument MDL
% 
%   T                       Description of argument T
% 
%   Q                       Description of argument Q



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-31
% Changelog:
%   2022-08-31
%       * Keep user data for axes and for timer separate to avoid passing around
%       too large objects
%   2022-08-29
%       * Initial release



%% Parse arguments

% ANIMATE(MDL, T, Q)
% ANIMATE(MDL, T, Q, Name, Value)
narginchk(3, Inf);

% Extract a figure object from the variable list of arguments
[ax, args, nargs] = axescheck(mdl, t, q, varargin{:});

% ANIMATE(AX, MDL, T, Q)
% ANIMATE(AX, MDL, T, Q, Name, Value)
if ~isempty(ax)
  narginchk(4, Inf);
end

% ANIMATE(___)
% HT = ANIMATE(___)
nargoutchk(0, 1);

% Extract arguments
mdl = args{1};
t   = args{2};
q   = args{3};
args([1,2,3]) = [];



%% Prepare axis

% New axis object
if isempty(ax)
  ax = newplot(ax);
end

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');

% Get all variable arguments as keyword arguments
args = KWArgs(args{:});

% Frames per second of animation and timestep per frame.
fps = pop(args, 'FPS', 25);
prd  = round(1 / fps, 3);

% Vector of timer time stamps
% tt = fps2t(fps, t(1), t(end));
tt = timespace(t(1), t(end), prd);

% Find indices of time vector that match the best the values in the timer
% values.
[~, indt] = min(abs(t(:) - tt(:).'));

% Reduce time and state vector to only the values matching the timer's times
t  = t(indt);
nt = numel(t);
q_ = cell(1, nt);
for it = 1:nt
  q__ = repmat(robotics.state.joint(), 1, mdl.NJoints);
  for ij = 1:mdl.NJoints
    q__(ij).q     = q(ij).q(:,indt(it));
    q__(ij).qdot  = q(ij).qdot(:,indt(it));
    q__(ij).qddot = q(ij).qddot(:,indt(it));
  end
  q_{it} = q__;
end



%% Prepare Timer

% User data of axes
aud         = struct();
aud.Model   = mdl;
aud.Q       = q_;
aud.Time    = t;
ax.UserData = mergestructs(ax.UserData, aud);

% User data of timer
tud = struct();
tud.TStart = t(1);
tud.TEnd = t(end);
tud.FPS   = fps;
tud.Title = pop(args, 'Title', @(t_, T) sprintf('$%.2f / %.2f\\mathrm{s}$', t_, T));
tud.HP    = visualization.draw(aud.Model, aud.Time(1), aud.Q{1});
tud.Tic   = tic();

tud.StartFcn = [ ...
  { @animate_cb_start } ...
  , parse_callbacks('StartFcn', pop(args, 'StartFcn', {})) ...
];
tud.UpdateFcn = [ ...
  { @animate_cb_update } ...
  , parse_callbacks('UpdateFcn', pop(args, 'UpdateFcn', {})) ...
];
tud.StopFcn = [ ...
  { @animate_cb_stop } ...
  parse_callbacks('StopFcn', pop(args, 'StopFcn', {})) ...
];
tud.NStartFcn  = numel(tud.StartFcn);
tud.NUpdateFcn = numel(tud.UpdateFcn);
tud.NStopFcn   = numel(tud.StopFcn);

% Create a timer object
ht = timer( ...
    'BusyMode'      , 'queue' ...
  , 'ExecutionMode' , 'fixedRate' ...
  , 'Period'        , prd ... # in seconds
  , 'StartDelay'    , 1 ...   # in seconds
  , 'StartFcn'      , {@animate_timer_start, ax} ...
  , 'StopFcn'       , {@animate_timer_stop, ax} ...
  , 'TasksToExecute', nt ...
  , 'TimerFcn'      , {@animate_timer_update, ax} ...
  , 'UserData'      , tud ...
);



%% Finalizationss

% HT = ANIMATE(___)
if nargout > 0
  varargout{1} = ht;

% ANIMATE(___)
else
  start(ht);
  
end


end


function clbks = parse_callbacks(fcnn, clbk)
%% PARSE_CALLBACKS



% Default start callback: empty/does nothing
clbks = {};

% Loop over all given callbacks
if ~isempty(clbk)
  % Init output
  clbks = cell(size(clbk));
  
  % If given as a cell...
  if iscell(clbk)
    % Loop over every callback and check its a char or function_handle;
    for ifh = 1:numel(clbk)
      % Not the correct data type?
      if ~ ( ischar(clbk{ifh}) || isa(clbk{ifh}, 'function_handle') )
        throwAsCaller(MException('VISUALIZATION:ANIMATE:InvalidFcn', 'All %s callbacks must be char or function_handle.', fcnn));
        
      end

      % Convert char functions to actual callable functions
      if ischar(clbk{ifh})
        clbks{ifh} = @(tmr, ax) eval(clbk{ifh});
        
      % Move function_handles right to the return value
      else
        clbks{ifh} = clbk{ifh};
        
      end
      
    end
    
  % Not a cell, then make it one
  else
    clbks = parse_callbacks(fcnn, {clbk});
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
