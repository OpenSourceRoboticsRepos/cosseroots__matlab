classdef RandomMethodTestCase < matlab.unittest.TestCase
  %% RANDOMMETHODTESTCASE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    sRng
    
  end
  
  
  
  %% SETUP OF TEST METHODS
  methods ( TestMethodSetup )
    
    function setRng(obj)
      %% SETRNG
      
      
      
      obj.sRng = rng();
      rng('shuffle', 'twister');
      
    end
    
  end
  
  
  
  %% TEARDOWN OF TEST METHODS
  methods ( TestMethodTeardown )
    
    function resetRng(obj)
      %% RESETRNG
      
      
      
      rng(obj.sRng);
      
    end
    
  end
  
end
