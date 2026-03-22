import { MegaProvider } from "./context/MegaContext";
import { GlobalStyle } from "./styles/GlobalStyle";
import { Painel } from "./components/Painel";

function App() {
  return (
    <MegaProvider>
      <GlobalStyle />
      <div className="App">
        <Painel />
      </div>
    </MegaProvider>
  );
}

export default App;