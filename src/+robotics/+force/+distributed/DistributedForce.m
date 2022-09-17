classdef DistributedForce < robotics.force.Force
  %% DISTRIBUTEDFORCE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = DistributedForce(varargin)
      %% DISTRIBUTEDFORCE
      
      
      
      % Construct object
      obj@robotics.force.Force();
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
      end
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods ( Sealed )
    
    function F = value(obj, s, t, k)
      %% VALUE
      %
      % F = VALUEIMPL(OBJ, T, K)
      %
      % Inputs:
      %
      %   S                 1xS array
      %
      %   T                 1xT array
      %
      %   K                 7xT array
      %
      % Outputs:
      %
      %   F                 6xSxT array
      
      
      
      F = valueImpl(obj, s, t, k);
      
    end
    
    
    function vF = variation(obj, s, t, k, vk)
      %% VARIATION
      %
      % VF = VARIATION(OBJ, T, K, VK)
      %
      % Inputs:
      %
      %   S                 1xS array
      %
      %   T                 1xT array
      %
      %   K                 7xT array
      %
      %   VK                6xVxSxT array
      %
      % Outputs:
      %
      %   VF                6xVxSxT array
      
      
      
      vF = variationImpl(obj, s, t, k, vk);
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = valueImpl(obj, s, t, k)
      %% VALUEIMPL
      
      
      
      f = zeros(6, numel(s), numel(t));
      
    end
    
    
    function vf = variationImpl(obj, s, t, k, vk);
      %% VARIATIONIMPL
      
      
      
      vf = zeros(6, size(vk, 2), numel(s), numel(t));
      
    end
    
  end
  
end
