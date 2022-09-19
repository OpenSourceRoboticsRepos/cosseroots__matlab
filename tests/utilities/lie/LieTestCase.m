classdef LieTestCase < matlab.unittest.TestCase
  %% LIETESTCASE
  
  
  
  properties ( TestParameter )
    
    A = { zeros(6, 1) , rand(6, 1) , zeros(6, 13) , rand(6, 13) }
    
    B = { zeros(6, 1) , rand(6, 1) , zeros(6, 13) , rand(6, 13) }
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test )%, ParameterCombination = 'pairwise' )
    
    function testCommutationAdy(obj, A, B)
      %% TESTCOMMUTATIONADY
      
      
      
      % Ground truth
      g = pagemult(ady(A), B);
      % Candidate
      c = permute(pagemult(-ady(B), A), [1, 3, 2]);
      
      % Import constraints
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance;
      
      % Assert
      assertThat(obj, c, IsEqualTo(g, 'Within', AbsoluteTolerance(1e-12)));
      
    end
    
    
    function testCommutationAdyT(obj, A, B)
      %% TESTCOMMUTATIONADYT
      
      
      
      % Ground truth
      g = pagemult(permute(ady(A), [2, 1, 3]), B);
      % Candidate
      c = permute(pagemult(permute(-adaty(B), [2, 1, 3]), A), [1, 3, 2]);
      
      % Import constraints
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance;
      
      % Assert
      assertThat(obj, c, IsEqualTo(g, 'Within', AbsoluteTolerance(1e-12)));
      
    end
    
    
    function testTransposeAdy(obj, A)
      %% TESTTRANSPOSEADY
      
      
      
      % Ground truth
      g = permute(ady(A), [2, 1, 3]);
      % Candidate
      c = adyt(A);
      
      % Import constraints
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance;
      
      % Assert
      assertThat(obj, c, IsEqualTo(g, 'Within', AbsoluteTolerance(1e-12)));
      
    end
    
  end
  
end
