classdef ( Sealed ) Ground < smms.internal.Base ...
    & smms.internal.Named
  %% GROUND
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Ground()
      %% GROUND
      
      
      
      obj@smms.internal.Base();
      obj@smms.internal.Named();
      
      obj.Name = 'ground';
      
    end
    
  end
  
end
