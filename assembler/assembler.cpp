#include <iostream>
#include <sstream>
#include <string>
#include <vector>
#include <climits>
#include <stdexcept>
#include <fstream>
#include <iomanip>
#include <cstdlib>

using namespace std;

vector<string> splitWords(const string& str) {
  istringstream iss(str);
  vector<string> words;
  string word;

  while (iss >> word) {
    words.push_back(word);
  }

  return words;
}

bool is_num(char s) {
  return (s >= '0' && s <= '9');
}

int parse_register(string word, bool comma_required) {
  if (comma_required) {
    if (word.empty() || word.back() != ',') {
      return -1;
    }
    word.pop_back();
  } else {
    if (!word.empty() && word.back() == ',') {
      return -1;
    }
  }

  if (word.size() < 2 || word[0] != 'x') {
    return -1;
  }

  for (size_t i = 1; i < word.size(); i++) {
    if (!is_num(word[i])) {
      return -1;
    }
  }

  if (word.substr(1).size() > 2) {
    return -1;
  }
  int reg = stoi(word.substr(1));
  if (reg < 0 || reg > 31) {
    return -1;
  }

  return reg;
}

int parse_imm(string word, int min_val, int max_val) {
  if (word.empty()) {
    return INT_MAX;
  }
  if (word[0] != '-' && !is_num(word[0])) {
    return INT_MAX;
  }
  if (word[0] == '-' && word.size() == 1) {
    return INT_MAX;
  }
  for (size_t i = 1; i < word.size(); i++) {
    if (!is_num(word[i])) {
      return INT_MAX;
    }
  }
  if ((word.size() == 7 && word[0] != '1') || (word.size() > 7 && word[0] != '-')) {
    return INT_MAX;
  }
  if ((word.size() == 8 && word[0] == '-' && word[1] != '1') || (word.size() > 8 && word[0] == '-')) {
    return INT_MAX;
  }
  int imm = stoi(word);
  if (imm <= max_val && imm >= min_val) {
    return imm;
  }
  return INT_MAX;
}

vector<int> parse_imm_and_rs1(string word, int min_val, int max_val) {
  vector<int> output(2);
  int imm_size = 0;
  if (word.empty()) {
    output[0] = INT_MAX;
    output[1] = -1;
    return output;
  }
  if (word[0] == '-') {
    imm_size++;
  }
  while (imm_size < word.size() && is_num(word[imm_size])) {
    imm_size++;
  }
  if (imm_size >= word.size()) {
    output[0] = INT_MAX;
    output[1] = -1;
    return output;
  }
  if (word[imm_size] != '(' || word.back() != ')') {
    output[0] = INT_MAX;
    output[1] = -1;
    return output;
  }
  output[0] = parse_imm(word.substr(0, imm_size), min_val, max_val);
  output[1] = parse_register(word.substr(imm_size + 1, word.size() - imm_size - 2), false);
  return output;
}

vector<int> r_type(string rd_word, string rs1_word, string rs2_word) {
  vector<int> result(4);
  result[1] = parse_register(rd_word, true);
  result[2] = parse_register(rs1_word, true);
  result[3] = parse_register(rs2_word, false);
  result[0] = (result[1] != -1 && result[2] != -1 && result[3] != -1);
  return result;
}

vector<int> imm_w_commas(string rd_word, string rs1_word, string immediate, int min_val, int max_val) {
  vector<int> result(4);
  result[1] = parse_register(rd_word, true);
  result[2] = parse_register(rs1_word, true);
  result[3] = parse_imm(immediate, min_val, max_val);
  result[0] = (result[1] != -1 && result[2] != -1 && result[3] != INT_MAX);
  return result;
}

vector<int> imm_w_commas_one_reg(string rd_word, string immediate, int min_val, int max_val) {
  vector<int> result(3);
  result[1] = parse_register(rd_word, true);
  result[2] = parse_imm(immediate, min_val, max_val);
  result[0] = (result[1] != -1 && result[2] != INT_MAX);
  return result;
}

vector<int> imm_w_parentheses(string rs2_word, string imm_and_rs1_word, int min_val, int max_val) {
  vector<int> result(4);
  result[1] = parse_register(rs2_word, true);
  vector<int> imm_and_rs1 = parse_imm_and_rs1(imm_and_rs1_word, min_val, max_val);
  result[2] = imm_and_rs1[0];
  result[3] = imm_and_rs1[1];
  result[0] = (result[1] != -1 && result[2] != INT_MAX && result[3] != -1);
  return result;
}

unsigned int encode_r_type(int funct7, int rs2, int rs1, int funct3, int rd, int opcode) {
  unsigned int machine_code = 0;

  machine_code |= (funct7 & 0x7F) << 25;
  machine_code |= (rs2 & 0x1F) << 20;
  machine_code |= (rs1 & 0x1F) << 15;
  machine_code |= (funct3 & 0x07) << 12;
  machine_code |= (rd & 0x1F) << 7;
  machine_code |= (opcode & 0x7F);

  return machine_code;
}

unsigned int encode_i_type(int imm, int rs1, int funct3, int rd, int opcode) {
  unsigned int machine_code = 0;

  machine_code |= (imm & 0xFFF) << 20;
  machine_code |= (rs1 & 0x1F)  << 15;
  machine_code |= (funct3 & 0x07)  << 12;
  machine_code |= (rd & 0x1F)  << 7;
  machine_code |= (opcode & 0x7F);

  return machine_code;
}

unsigned int encode_b_type(int imm, int rs2, int rs1, int funct3, int opcode) {
  unsigned int machine_code = 0;

  machine_code |= ((imm >> 12) & 0x01) << 31;
  machine_code |= ((imm >> 5) & 0x3F) << 25;
  machine_code |= (rs2 & 0x1F) << 20;
  machine_code |= (rs1 & 0x1F) << 15;
  machine_code |= (funct3 & 0x07) << 12;
  machine_code |= ((imm >> 1) & 0x0F) << 8;
  machine_code |= ((imm >> 11) & 0x01) << 7;
  machine_code |= (opcode & 0x7F);

  return machine_code;
}

unsigned int encode_j_type(int imm, int rd, int opcode) {
  unsigned int machine_code = 0;

  machine_code |= ((imm >> 20) & 0x01)  << 31;
  machine_code |= ((imm >> 1)  & 0x3FF) << 21;
  machine_code |= ((imm >> 11) & 0x01)  << 20;
  machine_code |= ((imm >> 12) & 0xFF)  << 12;
  machine_code |= (rd          & 0x1F)  << 7;
  machine_code |= (opcode      & 0x7F);

  return machine_code;
}

unsigned int encode_s_type(int imm, int rs2, int rs1, int funct3, int opcode) {
  unsigned int machine_code = 0;

  machine_code |= ((imm >> 5) & 0x7F) << 25;
  machine_code |= (rs2        & 0x1F) << 20;
  machine_code |= (rs1        & 0x1F) << 15;
  machine_code |= (funct3     & 0x07) << 12;
  machine_code |= (imm        & 0x1F) << 7;
  machine_code |= (opcode     & 0x7F);

  return machine_code;
}

unsigned int assemble(string instruction, int address) {
  vector<string> str = splitWords(instruction);

  if (str.size() == 4 && str[0] == "add") {
    vector<int> add_arr = r_type(str[1], str[2], str[3]);

    if (add_arr[0] == 0) {
      throw runtime_error("Invalid add instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, add_arr[3], add_arr[2], 0b000, add_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "sub") {
    vector<int> sub_arr = r_type(str[1], str[2], str[3]);

    if (sub_arr[0] == 0) {
      throw runtime_error("Invalid sub instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0100000, sub_arr[3], sub_arr[2], 0b000, sub_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "and") {
    vector<int> and_arr = r_type(str[1], str[2], str[3]);

    if (and_arr[0] == 0) {
      throw runtime_error("Invalid and instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, and_arr[3], and_arr[2], 0b111, and_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "or") {
    vector<int> or_arr = r_type(str[1], str[2], str[3]);

    if (or_arr[0] == 0) {
      throw runtime_error("Invalid or instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, or_arr[3], or_arr[2], 0b110, or_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "xor") {
    vector<int> xor_arr = r_type(str[1], str[2], str[3]);

    if (xor_arr[0] == 0) {
      throw runtime_error("Invalid xor instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, xor_arr[3], xor_arr[2], 0b100, xor_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "slt") {
    vector<int> slt_arr = r_type(str[1], str[2], str[3]);

    if (slt_arr[0] == 0) {
      throw runtime_error("Invalid slt instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, slt_arr[3], slt_arr[2], 0b010, slt_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "sltu") {
    vector<int> sltu_arr = r_type(str[1], str[2], str[3]);

    if (sltu_arr[0] == 0) {
      throw runtime_error("Invalid sltu instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, sltu_arr[3], sltu_arr[2], 0b011, sltu_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "sll") {
    vector<int> sll_arr = r_type(str[1], str[2], str[3]);

    if (sll_arr[0] == 0) {
      throw runtime_error("Invalid sll instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, sll_arr[3], sll_arr[2], 0b001, sll_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "srl") {
    vector<int> srl_arr = r_type(str[1], str[2], str[3]);

    if (srl_arr[0] == 0) {
      throw runtime_error("Invalid srl instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000000, srl_arr[3], srl_arr[2], 0b101, srl_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "sra") {
    vector<int> sra_arr = r_type(str[1], str[2], str[3]);

    if (sra_arr[0] == 0) {
      throw runtime_error("Invalid sra instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0100000, sra_arr[3], sra_arr[2], 0b101, sra_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "mul") {
    vector<int> mul_arr = r_type(str[1], str[2], str[3]);

    if (mul_arr[0] == 0) {
      throw runtime_error("Invalid mul instruction");
    } else {
      unsigned int machine_code = encode_r_type(0b0000001, mul_arr[3], mul_arr[2], 0b000, mul_arr[1], 0b0110011);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "addi") {
    vector<int> addi_arr = imm_w_commas(str[1], str[2], str[3], -2048, 2047);

    if (addi_arr[0] == 0) {
      throw runtime_error("Invalid addi instruction");
    } else {
      unsigned int machine_code = encode_i_type(addi_arr[3], addi_arr[2], 0b000, addi_arr[1], 0b0010011);
      return machine_code;
    }
  } else if (str.size() == 3 && str[0] == "jalr") {
    vector<int> jalr_arr = imm_w_parentheses(str[1], str[2], -2048, 2047);

    if (jalr_arr[0] == 0) {
      throw runtime_error("Invalid jalr instruction");
    } else {
      unsigned int machine_code = encode_i_type(jalr_arr[2], jalr_arr[3], 0b000, jalr_arr[1], 0b1100111);
      return machine_code;
    }
  } else if (str.size() == 4 && str[0] == "bne") {
    vector<int> bne_arr = imm_w_commas(str[1], str[2], str[3], 0, INT_MAX - 1);

    int offset = bne_arr[3] - address;
    if (bne_arr[0] == 0 || offset < -4096 || offset > 4094 || offset % 2 != 0) {
      throw runtime_error("Invalid bne instruction");
    } else {
      unsigned int machine_code = encode_b_type(offset, bne_arr[2], bne_arr[1], 0b001, 0b1100011);
    return machine_code;
    }
  } else if (str.size() == 3 && str[0] == "jal") {
    vector<int> jal_arr = imm_w_commas_one_reg(str[1], str[2], 0, INT_MAX - 1);

    int offset = jal_arr[2] - address;
    if (jal_arr[0] == 0 || offset < -1048576 || offset > 1048574 || offset % 2 != 0) {
      throw runtime_error("Invalid jal instruction");
    } else {
      unsigned int machine_code = encode_j_type(offset, jal_arr[1], 0b1101111);
      return machine_code;
    }
  } else if (str.size() == 3 && str[0] == "lw") {
    vector<int> lw_arr = imm_w_parentheses(str[1], str[2], -2048, 2047);

    if (lw_arr[0] == 0) {
      throw runtime_error("Invalid lw instruction");
    } else {
      unsigned int machine_code = encode_i_type(lw_arr[2], lw_arr[3], 0b010, lw_arr[1], 0b0000011);
      return machine_code;
    }
  } else if (str.size() == 3 && str[0] == "sw") {
    vector<int> sw_arr = imm_w_parentheses(str[1], str[2], -2048, 2047);

    if (sw_arr[0] == 0) {
      throw runtime_error("Invalid sw instruction");
    } else {
      unsigned int machine_code = encode_s_type(sw_arr[2], sw_arr[1], sw_arr[3], 0b010, 0b0100011);
      return machine_code;
    }
  }

  throw runtime_error("Invalid instruction");
}

void write_program(vector<string> instructions) {
  ofstream file("program.hex");

  if (!file.is_open()) {
    throw runtime_error("Could not open program.hex");
  }
  for (int i = 0; i < instructions.size(); i++) {
    unsigned int address = i * 4;
    unsigned int machine_code = assemble(instructions[i], address);
    file << hex << setw(8) << setfill('0') << machine_code << endl;
  }
  file.close();
}

int main(int argc, char* argv[]) {

  if (argc != 3) {
    cerr << "Usage: assembler <address> <instruction>" << endl;
    return 1;
  }

  int address = stoi(argv[1]);
  string instruction = argv[2];

  try {
    unsigned int machine_code = assemble(instruction, address);

    cout << hex << setw(8) << setfill('0') << machine_code << endl;
  }
  catch (const exception& e) {
    cerr << "Assembly error: " << e.what() << endl;
    return 1;
  }

  return 0;
}