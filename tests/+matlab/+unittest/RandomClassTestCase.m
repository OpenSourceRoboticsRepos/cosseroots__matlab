classdef RandomClassTestCase < matlab.unittest.TestCase
  %% RANDOMCLASSTESTCASE
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    rngSeed
    
    rngGenerator
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RandomClassTestCase(seed, generator)
      %% RANDOMCLASSTESTCASE
      
      
      
      % RANDOMCLASSTESTCASE(SEED)
      % RANDOMCLASSTESTCASE(SEED, GENERATOR)
      narginchk(1, 2);
      
      % RANDOMCLASSTESTCASE(SEED)
      if nargin < 2 || isempty(generator)
        generator = 'twister';
      end
      
      % Construct object
      obj@matlab.unittest.TestCase();
      
      % Set defaults
      obj.rngSeed      = seed;
      obj.rngGenerator = generator;
      
    end
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    sRng
    
  end
  
  
  
  %% SETUP OF TESTS CLASS
  methods ( TestClassSetup )
    
    function storeRng(obj)
      %% STORERNG
      
      
      
      obj.sRng = rng();
      
    end
    
  end
  
  
  
  %% SETUP OF TEST METHOD
  methods ( TestMethodSetup )
    
    function setRng(obj)
      %% SETRNG
      
      
      
      rng(obj.rngSeed, obj.rngGenerator);
      
    end
    
  end
  
  
  
  %% TEARDOWN OF TEST CLASS
  methods ( TestClassTeardown )
    
    function resetRng(obj)
      %% RESETRNG
      
      
      
      rng(obj.sRng);
      
    end
    
  end
  
end
