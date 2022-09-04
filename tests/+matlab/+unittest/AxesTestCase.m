classdef ( Abstract ) AxesTestCase < matlab.unittest.TestCase
  %% AXESTESTCASE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = protected )
    
    % Figure object
    Figure
    
    % Current axes
    Axes
    
  end
  
  
  
  %% SETUP OF CLASS
  methods ( TestClassSetup )
    
    function makeFigure(obj)
      %% MAKEFIGURE
      
      
      
      obj.Figure = figure('Visible', 'off', 'Name', class(obj));
      
    end
    
  end
  
  
  
  %% SETUP OF METHOD
  methods ( TestMethodSetup )
    
    function makeAxes(obj)
      %% MAKEAXES
      
      
      
      obj.Axes = axes(obj.Figure);
      
    end
    
  end
  
  
  
  %% TEARDOWN OF CLASS
  methods ( TestClassTeardown )
    
    function showFigure(obj)
      %% SHOWFIGURE
      
      
      
      obj.Figure.Visible = 'on';
      drawnow();
      
    end
    
  end
  
end
