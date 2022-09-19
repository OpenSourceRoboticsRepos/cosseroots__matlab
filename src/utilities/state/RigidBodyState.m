classdef RigidBodyState < KinematicState
  %% RIGIDBODYSTATE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidBodyState(g, eta, etadot)
      %% RIGIDBODYSTATE
      
      
      
      % KINEMATICSTATE()
      % KINEMATICSTATE(G)
      % KINEMATICSTATE(G, ETA)
      % KINEMATICSTATE(G, ETA, ETADOT)
      narginchk(0, 3);
      
      % KINEMATICSTATE(G)
      if nargin < 1 || isempty(g)
        g = tformzero();
      end
      
      % Number of data points
      nc = size(g, 2);
      
      % KINEMATICSTATE(G)
      if nargin < 2 || isempty(eta)
        eta = twistzero(nc);
      end
      
      % KINEMATICSTATE(G, ETA)
      if nargin < 3 || isempty(etadot)
        etadot = 0 .* eta;
      end
      
      % Construct object
      obj@KinematicState(g, eta, etadot);
      
    end
    
  end
  
  
  
  %% STATIC CASTING METHODS
  methods ( Static )
    
    function b = cast(a, varargin)
      %% CAST
      
      
      if isa(a, 'RigidBodyState')
        b = a;
      
      elseif isa(a, 'KinematicState')
        b = RigidBodyState(state2pos(a), state2vel(a), state2acc(a));
        
      elseif isnumeric(a)
          % Pad array a to have exactly 19 rows
          a = padarray(a,  19 - size(a, 1), 0, 'post');

          % CAST([ G ; ETA ; ETADOT ])
          b = RigidBodyState(a(1:7,:), a(8:13,:), a(14:19,:));
        
      elseif iscell(a)
        b = cellfun(@(a_) RigidBodyState.cast(a_, 'RigidBodyState'), a, 'UniformOutput', false);
        
      else
        b = RigidBodyState();
        
      end
      
    end
    
  end
  
end
