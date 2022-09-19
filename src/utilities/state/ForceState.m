classdef ForceState
  %% STATE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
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
      
      [ni, mi] = size(inrtl, [ 1 , 2 ]);
      [na, ma] = size(acttn, [ 1 , 2 ]);
      mc = max([mi, ma]);
      
      % Store data
      obj.Inertial  = repmat(inrtl, [ 1 , 1 + ( mc - mi ) ]);
      obj.Actuation = repmat(acttn, [ 1 , 1 + ( mc - ma ) ]);
      
    end
    
    
    function obj = fill(obj, varargin)
      %% FILL
      
      
      
      % One big matrix of data
      a = cat(1, varargin{:});
      % Count number of rows
      nrws = [ size(obj.Inertial, 1) , size(obj.Actuation, 1) ];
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
      obj.Inertial  = b{1};
      obj.Actuation = b{2};
      
    end
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    function b = cast(a, varargin)
      %% CAST
      
      
      
      if isa(a, 'ForceState')
        b = a;
        
      elseif isnumeric(a)
          % CAST([ F ; FA ])
          if 6 < size(a, 1)
            b = ForceState(a(1:6,:), a(7:end,:));
            
          % CAST([ FA ])
          else
            b = ForceState(a);
            
          end
          
      elseif iscell(a)
        b = cellfun(@(a_) ForceState.cast(a_, 'ForceState'), a, 'UniformOutput', false);
        
      else
        b = ForceState();
        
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
      
      
      
      d = cat(1, [ obj.Inertial ], [ obj.Actuation ]);
      
    end
    
    
    function [inrtl, acttn] = split(obj)
      %% SPLIT
      
      
      
      nargoutchk(0, 3);
      
      inrtl = [ obj.Inertial ];
      acttn = [ obj.Actuation ];
      
    end
    
  end
  
  
  
  %% EXTRACTION METHODS
  methods
    
    function f = state2inertial(obj)
      %% STATE2INERTIAL
      
      
      
      f = [ obj.Inertial ];
      
    end
    
    
    function fa = state2actuation(obj)
      %% STATE2ACTUATION
      
      
      
      fa = [ obj.Actuation ];
      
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
