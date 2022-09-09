classdef Spatial < handle
  %% SPATIAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Spatial()
      %% SPATIAL
      
      
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Sealed )
    
    function im = spatialinertiamatrix(obj, m)
      %% SPATIALINERTIAMATRIX
      
      
      
      im = m * blkdiag(inertiatensor(obj), eye(3, 3));
      
    end
    
    
    function it = inertiatensor(obj)
      %% INERTIATENSOR
      
      
      
      it = inertiatensorImpl(obj);
      
    end
    
  end
  
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      it = zeros(3, 3);
      
    end
    
  end
  
end
