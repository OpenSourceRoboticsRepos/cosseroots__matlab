classdef KinetostaticState < KinematicState ...
    & ForceState
  %% KINETOSTATICSTATE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = KinetostaticState(pos, vel, acc, inertf, applf)
      %% KINETOSTATICSTATE
      
      
      
      % KINETOSTATICSTATE()
      % KINETOSTATICSTATE(POS)
      % KINETOSTATICSTATE(POS, VEL)
      % KINETOSTATICSTATE(POS, VEL, ACC)
      % KINETOSTATICSTATE(POS, VEL, ACC, INERTIALF)
      % KINETOSTATICSTATE(POS, VEL, ACC, INERTIALF, APPLIEDF)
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
      if nargin < 4 || isempty(inertf)
        inertf = zeros(6, size(pos, 2));
      end
      
      % KINETOSTATICSTATE(POS, VEL, ACC, INERTF)
      if nargin < 5 || isempty(applf)
        applf = zeros(0, size(pos, 2));
      end
      
      % Construct object
      obj@KinematicState(pos, vel, acc);
      obj@ForceState(inertf, applf);
      
    end
    
  end
  
  
  
  %% STATIC CASTING METHODS
  methods ( Static )
    
    function b = cast(a, varargin)
      %% CAST
      
      
      
      if isa(a, 'KinetostaticState')
        b = a;
      
      elseif isa(a, 'KinematicState')
        b = KinetostaticState(state2pos(a), state2vel(a), state2acc(a));
        
      elseif isa(a, 'ForceState')
        b = KinetostaticState([], [], [], state2inertial(a), state2actuation(a));
        
      elseif isnumeric(a)
        b = KinetostaticState(a);
        
      elseif iscell(a)
        b = cellfun(@(a_) cast(a_, 'KinetostaticState'), a, 'UniformOutput', false);
        
      else
        b = KinetostaticState();
        
      end
      
    end
    
  end
  
  
  
  %% OVERLOADED METHODS
  methods
    
    function obj = repmat(obj, varargin)
      %% REPMAT
      
      
      
      obj = repmat@KinematicState(obj, varargin{:});
      obj = repmat@ForceState(obj, varargin{:});
      
    end
    
    
    function obj = flip(obj, varargin)
      %% FLIP
      
      
      
      obj = flip@KinematicState(obj, varargin{:});
      obj = flip@ForceState(obj, varargin{:});
      
    end
    
    
    function d = raw(obj)
      %% RAW
      
      
      
      d = cat(1, raw@KinematicState(obj), raw@ForceState(obj));
      
    end
    
  end
  
end
