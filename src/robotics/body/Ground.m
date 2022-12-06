classdef ( Sealed ) Ground < smms.internal.Base ...
    & smms.internal.Named
  %% GROUND
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    T0 (4, 4) double = tformzeros()
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Ground(varargin)
      %% GROUND
      
      
      
      obj@smms.internal.Base();
      obj@smms.internal.Named();
      
      obj.Name = 'ground';
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
end
