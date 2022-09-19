classdef KinematicState
  %% KINEMATICSTATE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Generalized positions
    Position
    
    % Generalized velocities
    Velocity
    
    % Generalized accelerations
    Acceleration
    
  end
  
  
  
  %% READ-ONLY HIDDEN DATA
  properties ( Hidden , Dependent , SetAccess = private )
    
    % Raw data of the whole object
    RawData
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = KinematicState(pos, vel, acc)
      %% KINEMATICSTATE
      
      
      
      % KINEMATICSTATE()
      % KINEMATICSTATE(POS)
      % KINEMATICSTATE(POS, VEL)
      % KINEMATICSTATE(POS, VEL, ACC)
      narginchk(0, 3);
      
      % KINEMATICSTATE(POS)
      if nargin < 1 || isempty(pos)
        pos = zeros(0, 1);
      end
      
      % KINEMATICSTATE(POS)
      if nargin < 2 || isempty(vel)
        vel = 0 .* pos;
      end
      
      % KINEMATICSTATE(POS, VEL)
      if nargin < 3 || isempty(acc)
        acc = 0 .* vel;
      end
      
      % Ensure position, velocity, acceleration have the same number of columns
      [np, mp] = size(pos, [ 1 , 2 ]);
      [nv, mv] = size(vel, [ 1 , 2 ]);
      [na, ma] = size(acc, [ 1 , 2 ]);
      mc = max([ mp , mv , ma ]);
      
      % Store data
      obj.Position     = repmat(pos, [ 1 , 1 + ( mc - mp ) ]);
      obj.Velocity     = repmat(vel, [ 1 , 1 + ( mc - mv ) ]);
      obj.Acceleration = repmat(acc, [ 1 , 1 + ( mc - ma ) ]);
      
    end
    
    
    function obj = fill(obj, varargin)
      %% FILL
      
      
      
      % FILL(OBJ, KINEMATICSTATE())
      if nargin == 2 && isa(varargin{1}, 'KinematicState')
        a = varargin{1};
        b = { a.Position , a.Velocity , a.Acceleration };
        
      % FILL(OBJ, POS)
      % FILL(OBJ, POS, VEL)
      % FILL(OBJ, POS, VEL, ACC)
      else
        % Count number of rows
        nrws = [ size(obj.Position, 1) , size(obj.Velocity, 1) , size(obj.Acceleration, 1) ];
        
        % One big matrix of data
        a = cat(1, varargin{:});
        
        % Pad to right size
        b = mat2cell( ...
            padarray( ...
                a ...
              , sum(nrws) - size(a, 1) ...
              , 0 ...
              , 'post' ...
            ) ...
          , nrws);
      end
      
      % Overwrite local data
      obj.Position     = b{1};
      obj.Velocity     = b{2};
      obj.Acceleration = b{3};
      
    end
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    function b = cast(a, varargin)
      %% CAST
      
      
      
      if isa(a, 'KinematicState')
        b = a;
        
      elseif isnumeric(a)
        % CAST(A, 'SPLIT', [ NP , NV , NA ]);
        if nargin > 2 && strcmp('split', varargin{1})
          % Get number of rows as column vector
          nrws = reshape(varargin{2}, [], 1);
          
          % Pad array a to have exactly NRWS rows
          a = padarray(a,  sum(nrws) - size(a, 1), 0, 'post');
          
          % Split A into the right number of row-packets
          c = mat2cell(a, nrws);
          
          % Create state with correct list of arguments
          b = KinematicState(c{:});
          
        % Just one argument, no need to split
        else
          b = KinematicState(a);
          
        end
        
      elseif iscell(a)
        b = cellfun(@(a_) KinematicState.scast(a_, 'KinematicState'), a, 'UniformOutput', false);
        % CAST({ A })
        if size(a, 2) == 1
          b = b{1};
        end
        
      else
        b = KinematicState();
        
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
      
      
      
      d = cat(1, [ obj.Position ], [ obj.Velocity ], [ obj.Acceleration ]);
      
    end
    
    
    function [pos, vel, acc] = split(obj)
      %% SPLIT
      
      
      
      nargoutchk(0, 3);
      
      pos = [ obj.Position ];
      vel = [ obj.Velocity ];
      acc = [ obj.Acceleration ];
      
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
    
  end
  
  
  
  %% OVERLOADED METHODS
  methods
    
    function obj = repmat(obj, varargin)
      %% REPMAT
      
      
      
      obj.Position     = repmat(obj.Position    , varargin{:});
      obj.Velocity     = repmat(obj.Velocity    , varargin{:});
      obj.Acceleration = repmat(obj.Acceleration, varargin{:});
      
    end
    
    
    function obj = flip(obj, varargin)
      %% FLIP
      
      
      
      obj.Position     = flip(obj.Position    , varargin{:});
      obj.Velocity     = flip(obj.Velocity    , varargin{:});
      obj.Acceleration = flip(obj.Acceleration, varargin{:});
      
    end
    
    
    function obj = cat(dim, obj, varargin)
      %% CAT
      
      
      
      % Allow for both cases
      % CAT(OBJ, DIM, B1, B2, ___)
      % CAT(DIM, OBJ, B1, B2, ___)
      if isnumeric(obj) && isobject(dim)
        [dim, obj] = deal(obj, dim);
        
      end
      
      nrows = [ size(obj.Position, 1) , size(obj.Velocity, 1) , size(obj.Acceleration, 1) ];
      args  = varargin;
      nargs = numel(args);
      cpos  = cell(1, nargs);
      cvel  = cell(1, nargs);
      cacc  = cell(1, nargs);
      
      % Loop over each argument
      for iarg = 1:nargs
        cobj = KinematicState.cast(args{iarg}, 'split', nrows);
        cpos{iarg} = state2pos(cobj);
        cvel{iarg} = state2vel(cobj);
        cacc{iarg} = state2acc(cobj);
        
      end
      
      % Concatenate the different components
      obj.Position     = cat(dim, obj.Position    , cpos{:});
      obj.Velocity     = cat(dim, obj.Velocity    , cvel{:});
      obj.Acceleration = cat(dim, obj.Acceleration, cacc{:});
      
    end
    
    
    function obj = horzcat(obj, varargin)
      %% HORZCAT
      
      
      
      obj = dim(2, obj, varargin{:});
      
    end
    
    
    function obj = vertcat(obj, varargin)
      %% VERTCAT
      
      
      
      obj = dim(1, obj, varargin{:});
      
    end
    
  end
  
  
  
  %% BACKWARDS COMPATABILITY METHODS
  methods
    
    function v = j2q(obj)
      %% J2Q
      
      
      
      v = state2pos(obj);
      
    end
    
    
    function v = j2qdot(obj)
      %% J2QDOT
      
      
      
      v = state2vel(obj);
      
    end
    
    function v = j2qddot(obj)
      %% J2QDDOT
      
      
      
      v = state2acc(obj);
      
    end
    
    
    function v = d2xi(obj)
      %% D2XI
      
      
      
      v = state2pos(obj);
      
    end
    
    
    function v = d2xidot(obj)
      %% D2XIDOT
      
      
      
      v = state2vel(obj);
      
    end
    
    
    function v = d2xiddot(obj)
      %% D2XIDDOT
      
      
      
      v = state2acc(obj);
      
    end
    
  end
  
end
