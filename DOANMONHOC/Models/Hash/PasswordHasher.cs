using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace DOANMONHOC.Models.Hash
{
    public class PasswordHasher
    {
        public static string Hash(string plainPassword)
        {
            if (string.IsNullOrEmpty(plainPassword)) return null;
          
            return BCrypt.Net.BCrypt.HashPassword(plainPassword);
        }
        public static bool Verify(string plainPassword, string hashedPassword)
        {
            if (string.IsNullOrEmpty(plainPassword) || string.IsNullOrEmpty(hashedPassword))
                return false;

          
            return BCrypt.Net.BCrypt.Verify(plainPassword, hashedPassword);
        }
    }
}