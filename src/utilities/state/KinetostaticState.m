classdef KinetostaticState
  %% KINETOSTATICSTATE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Generalized positions
    Position
    
    % Generalized velocities
    Velocity
    
    % Generalized accelerations
    Acceleration
    
    % Inertial forces in space
    Inertial
    
    % Actuation forces i.e., applied forces
    Actuation
    
  end
  
  
  
  %% READ-ONLY HIDDEN DATA
  properties ( Hidden , Dependent , SetAccess = private )
    
    % Raw data of the whole object
    RawData
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = KinetostaticState(pos, vel, acc, inrtl, acttn)
      %% KINETOSTATICSTATE
      
      
      
      % KINETOSTATICSTATE()
      % KINETOSTATICSTATE(POS)
      % KINETOSTATICSTATE(POS, VEL)
      % KINETOSTATICSTATE(POS, VEL, ACC)
      % KINETOSTATICSTATE(POS, VEL, ACC, INERTIAL)
      % KINETOSTATICSTATE(POS, VEL, ACC, INERTIAL, ACTUATION)
      narginchk(0, 5);
      
      % KINETOSTATICSTATE(POS)
      if nargin < 1 || isempty(pos)
        pos = zeros(0, 1);
      end
      
      % KINETOSTATICSTATE(POS)
      if nargin < 2 || isempty(vel)
        vel = 0 .* pos;
      end
      
      % KINETOSTATICSTATE(POS, VEL)
      if nargin < 3 || isempty(acc)
        acc = 0 .* vel;
      end
      
      % KINETOSTATICSTATE(POS, VEL, ACC)
      if nargin < 4 || isempty(inrtl)
        inrtl = zeros(6, size(pos, 2));
      end
      
      % KINETOSTATICSTATE(POS, VEL, ACC, INERTIAL)
      if nargin < 5 || isempty(acttn)
        acttn = zeros(0, size(pos, 2));
      end
      
      % Ensure position, velocity, acceleration have the same number of columns
      [np, mp]  = size(pos  , [ 1 , 2 ]);
      [nv, mv]  = size(vel  , [ 1 , 2 ]);
      [na, ma]  = size(acc  , [ 1 , 2 ]);
      [na, mfi] = size(inrtl, [ 1 , 2 ]);
      [na, mfa] = size(acttn, [ 1 , 2 ]);
      mc = max([ mp , mv , ma , mfi , mfa ]);
      
      % Store data
      obj.Position     = repmat(pos  , [ 1 , 1 + ( mc - mp ) ]);
      obj.Velocity     = repmat(vel  , [ 1 , 1 + ( mc - mv ) ]);
      obj.Acceleration = repmat(acc  , [ 1 , 1 + ( mc - ma ) ]);
      obj.Inertial     = repmat(inrtl, [ 1 , 1 + ( mc - mfi ) ]);
      obj.Actuation    = repmat(acttn, [ 1 , 1 + ( mc - mfa ) ]);
      
    end
    
    
    function obj = fill(obj, varargin)
      %% FILL
      
      
      
      % One big matrix of data
      a = cat(1, varargin{:});
      % Count number of rows
      nrws = [ size(obj.Position, 1) , size(obj.Velocity, 1) , size(obj.Acceleration, 1) , size(obj.Inertial, 1) , size(obj.Actuation, 1 ) ];
      % Pad to right size
      b = mat2cell( ...
          padarray( ...
              a ...
            , sum(nrws) - size(a, 1) ...
            , 0 ...
            , 'post' ...
          ) ...
        , nrws);
      
      % Overwrite local data
      obj.Position     = b{1};
      obj.Velocity     = b{2};
      obj.Acceleration = b{3};
      obj.Inertial     = b{4};
      obj.Actuation    = b{5};
      
    end
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    function b = cast(a, varargin)
      %% CAST
      
      
      
      if isa(a, 'KinetostaticState')
        b = a;
        
      elseif isnumeric(a)
        % CAST(A, 'SPLIT', [ NP , NV , NA , NFI , NFA ]);
        if nargin > 2 && strcmp('split', varargin{1})
          % Get number of rows as column vector
          nrws = reshape(varargin{2}, [], 1);
          
          % Pad array a to have exactly NRWS rows
          a = padarray(a,  sum(nrws) - size(a, 1), 0, 'post');
          
          % Split A into the right number of row-packets
          c = mat2cell(a, nrws);
          
          % Create state with correct list of arguments
          b = KinetostaticState(c{:});
          
        % Just one argument, no need to split
        else
          b = KinetostaticState(a);
          
        end
        
      elseif iscell(a)
        b = cellfun(@(a_) KinetostaticState.cast(a_, 'KinetostaticState'), a, 'UniformOutput', false);
        % CAST({ A })
        if size(a, 2) == 1
          b = b{1};
        end
        
      else
        b = KinetostaticState();
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.RawData(obj)
      %% GET.RAWDATA
      
      
      
      v = raw(obj);
      
    end
    
  end
  
  
  
  %% ACCESS METHODS
  methods
    
    function d = raw(obj)
      %% RAW
      
      
      
      d = cat(1, [ obj.Position ], [ obj.Velocity ], [ obj.Acceleration ], [ obj.Inertial ] , [ obj.Actuation ]);
      
    end
    
    
    function [pos, vel, acc, inrtl, acttn] = split(obj)
      %% SPLIT
      
      
      
      nargoutchk(0, 5);
      
      pos   = [ obj.Position ];
      vel   = [ obj.Velocity ];
      acc   = [ obj.Acceleration ];
      inrtl = [ obj.Inertial ];
      acttn = [ obj.Actuation ];
      
    end
    
  end
  
  
  
  %% EXTRACTION METHODS
  methods
    
    function pos = state2pos(obj)
      %% STATE2POS
      
      
      
      pos = [ obj.Position ];
      
    end
    
    
    function vel = state2vel(obj)
      %% STATE2VEL
      
      
      
      vel = [ obj.Velocity ];
      
    end
    
    
    function acc = state2acc(obj)
      %% STATE2ACC
      
      
      
      acc = [ obj.Acceleration ];
      
    end
    
    
    function inrtl = state2inertial(obj)
      %% STATE2INERTIAL
      
      
      
      inrtl = [ obj.Inertial ];
      
    end
    
    
    function acttn = state2actuation(obj)
      %% STATE2ACTUATION
      
      
      
      acttn = [ obj.Actuation ];
      
    end
    
  end
  
  
  
  %% OVERLOADED METHODS
  methods
    
    function obj = repmat(obj, varargin)
      %% REPMAT
      
      
      
      obj.Position     = repmat(obj.Position    , varargin{:});
      obj.Velocity     = repmat(obj.Velocity    , varargin{:});
      obj.Acceleration = repmat(obj.Acceleration, varargin{:});
      obj.Inertial     = repmat(obj.Inertial    , varargin{:});
      obj.Actuation    = repmat(obj.Actuation   , varargin{:});
      
    end
    
    
    function obj = flip(obj, varargin)
      %% FLIP
      
      
      
      obj.Position     = flip(obj.Position    , varargin{:});
      obj.Velocity     = flip(obj.Velocity    , varargin{:});
      obj.Acceleration = flip(obj.Acceleration, varargin{:});
      obj.Inertial     = flip(obj.Inertial    , varargin{:});
      obj.Actuation    = flip(obj.Actuation   , varargin{:});
      
    end
    
  end
  
end
