classdef ForceState
  %% STATE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Inertial forces in space
    Inertial
    
    % Actuation forces i.e., applied forces
    Actuation
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = ForceState(inrtl, acttn)
      %% FORCESTATE
      
      
      
      % FORCESTATE()
      % FORCESTATE(INERTIAL)
      % FORCESTATE(INERTIAL, ACTUATION)
      narginchk(0, 2);
      
      % FORCESTATE()
      if nargin < 1 || isempty(inrtl)
        inrtl = zeros(6, 0);
      end
      
      % FORCESTATE(INERTIAL)
      if nargin < 2 || isempty(acttn)
        acttn = zeros(0, size(inrtl, 2));
      end
      
      % Store data
      obj.Inertial  = inrtl;
      obj.Actuation = acttn;
      
    end
    
  end
  
  
  
  %% STATIC CASTING METHODS
  methods ( Static )
    
    function b = cast(a, varargin)
      %% CAST
      
      
      
      if isa(a, 'ForceState')
        b = ForceState(state2inertial(a), state2actuation(a));
        
      elseif isnumeric(a)
          % CAST([ F ; FA ])
          if 6 < size(a, 1)
            b = ForceState(a(1:6,:), a(7:end,:));
            
            
          % CAST([ FA ])
          else
            b = ForceState(a);
            
          end
          
      elseif iscell(a)
        b = cellfun(@(a_) cast(a_, 'ForceState'), a, 'UniformOutput', false);
        
      else
        b = ForceState();
        
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function f = state2inertial(obj)
      %% STATE2INERTIAL
      
      
      
      f = [ obj.Inertial ];
      
    end
    
    
    function fa = state2actuation(obj)
      %% STATE2ACTUATION
      
      
      
      fa = [ obj.Actuation ];
      
    end
    
    
    function d = raw(obj)
      %% RAW
      
      
      
      d = cat(1, obj.Inertial, obj.Actuation);
      
    end
    
  end
  
  
  
  %% OVERLOADED METHODS
  methods
    
    function obj = repmat(obj, varargin)
      %% REPMAT
      
      
      
      obj.Inertial  = repmat(obj.Inertial , varargin{:});
      obj.Actuation = repmat(obj.Actuation, varargin{:});
      
    end
    
    
    function obj = flip(obj, varargin)
      %% FLIP
      
      
      
      obj.Inertial  = flip(obj.Inertial , varargin{:});
      obj.Actuation = flip(obj.Actuation, varargin{:});
      
    end
    
  end
  
end
